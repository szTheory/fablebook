defmodule Fablebook.TelemetryFixtures.RaisingBook do
  def __fablebook_book__, do: raise("PRIVATE_ERROR_SENTINEL")
end

defmodule Fablebook.TelemetryFixtures.ThrowingBook do
  def __fablebook_book__, do: throw({:private_throw, "PRIVATE_THROW_SENTINEL"})
end

defmodule Fablebook.TelemetryFixtures.ExitingBook do
  def __fablebook_book__, do: exit({:private_exit, "PRIVATE_EXIT_SENTINEL"})
end

defmodule Fablebook.TelemetryTest do
  use ExUnit.Case, async: false

  alias Fablebook.{Catalog, Error, Telemetry}
  alias Fablebook.CatalogFixtures

  @control_event [:fablebook, :catalog_typo, :probe, :stop]

  setup do
    test_pid = self()
    handler_id = "fablebook-telemetry-test-#{System.unique_integer([:positive])}"
    event_names = Telemetry.events() ++ [@control_event]

    assert :ok =
             :telemetry.attach_many(
               handler_id,
               event_names,
               &__MODULE__.handle_event/4,
               {test_pid, handler_id}
             )

    on_exit(fn -> :telemetry.detach(handler_id) end)
    %{handler_id: handler_id}
  end

  def handle_event(event, measurements, metadata, {owner, handler_id}) do
    fablebook_handlers =
      :telemetry.list_handlers([:fablebook])
      |> Enum.reject(&(&1.id == handler_id))

    send(owner, {:telemetry_observed, self(), event, measurements, metadata, fablebook_handlers})
  end

  test "the shipped event list contains each Catalog lifecycle event exactly once" do
    assert Telemetry.events() == [
             [:fablebook, :catalog, :build, :start],
             [:fablebook, :catalog, :build, :stop]
           ]

    assert length(Telemetry.events()) == MapSet.size(MapSet.new(Telemetry.events()))
  end

  test "a successful empty Catalog emits one safe start/stop pair with zero counts", %{
    handler_id: id
  } do
    assert [] == fablebook_handlers_except(id)
    assert {:ok, _catalog} = Catalog.build(CatalogFixtures.EmptyBook)
    assert [] == drain_observed()

    assert {:ok, %{stories: []}} = Catalog.load(CatalogFixtures.EmptyBook, "compile")
    events = drain_observed()

    assert_pair(events, :ok)
    [start_event, stop_event] = events
    assert start_event.metadata.source == "compile"
    assert stop_event.metadata.source == "compile"
    assert stop_event.metadata.story_count == 0
    assert stop_event.metadata.scenario_count == 0
    assert stop_event.measurements.duration >= 0
    assert [] == fablebook_handlers_except(id)
  end

  test "typed errors and raised, thrown, and exited callbacks terminate normally without leaking payloads" do
    for {book, expected_type} <- [
          {CatalogFixtures.MissingBook, :story_not_found},
          {Fablebook.TelemetryFixtures.RaisingBook, :invalid_scenario},
          {Fablebook.TelemetryFixtures.ThrowingBook, :invalid_scenario},
          {Fablebook.TelemetryFixtures.ExitingBook, :invalid_scenario}
        ] do
      assert {:error, %Error{type: ^expected_type}} = Catalog.load(book, "reload")
      events = drain_observed()
      assert_pair(events, :error)
      [start_event, stop_event] = events
      assert start_event.metadata.source == "reload"
      assert stop_event.metadata.error_type == expected_type
      refute Map.has_key?(stop_event.metadata, :reason)
      refute Map.has_key?(stop_event.metadata, :stacktrace)
      refute Map.has_key?(stop_event.metadata, :kind)
      refute inspect(events) =~ "PRIVATE_"
    end
  end

  test "parallel builds retain complete independent per-ID sequences" do
    results =
      [CatalogFixtures.EmptyBook, Fablebook.TelemetryFixtures.ThrowingBook]
      |> Enum.map(&Task.async(fn -> Catalog.load(&1, "compile") end))
      |> Enum.map(&Task.await(&1, :infinity))

    assert [{:ok, _}, {:error, %Error{type: :invalid_scenario}}] = results

    sequences =
      drain_observed()
      |> Enum.group_by(& &1.metadata.build_id)

    assert map_size(sequences) == 2

    Enum.each(sequences, fn {_build_id, events} ->
      assert Enum.map(events, & &1.event) == Telemetry.events()
      assert_pair(events, Enum.at(events, 1).metadata.outcome)
    end)

    assert sequences |> Map.keys() |> Enum.uniq() |> length() == 2
  end

  test "the span wrapper removes unapproved metadata before telemetry handlers see it" do
    build_id = System.unique_integer([:positive])

    assert :ok =
             Telemetry.span(
               [:fablebook, :catalog, :build],
               %{build_id: build_id, source: "compile", authored_value: "PRIVATE_SENTINEL"},
               fn ->
                 {:ok,
                  %{
                    build_id: build_id,
                    source: "compile",
                    outcome: :ok,
                    story_count: 0,
                    scenario_count: 0,
                    authored_value: "PRIVATE_SENTINEL"
                  }}
               end
             )

    events = drain_observed()
    assert_pair(events, :ok)
    refute inspect(events) =~ "PRIVATE_SENTINEL"
  end

  test "independent event-name parity catches omitted and wrong-prefix controls" do
    assert {:ok, _catalog} = Catalog.load(CatalogFixtures.EmptyBook, "bundle")
    assert_event_parity!(Enum.map(drain_observed(), & &1.event))

    assert_raise ExUnit.AssertionError, fn ->
      assert_event_parity!(Enum.drop(Telemetry.events(), -1))
    end

    assert {:ok, _catalog} = Catalog.load(CatalogFixtures.EmptyBook, "bundle")
    :telemetry.execute(@control_event, %{}, %{})
    observed = drain_observed()
    assert Enum.any?(observed, &(&1.event == @control_event))

    assert_raise ExUnit.AssertionError, fn ->
      assert_event_parity!(Enum.map(observed, & &1.event))
    end
  end

  test "metadata is positive-allowlisted and Fablebook owns no handlers", %{handler_id: id} do
    before = fablebook_handlers_except(id)
    assert before == []

    assert {:ok, _catalog} = Catalog.load(CatalogFixtures.DiscoveredBook, "compile")
    events = drain_observed()
    assert_pair(events, :ok)

    Enum.each(events, fn %{event: event, measurements: measurements, metadata: metadata} ->
      assert event in Telemetry.events()

      assert Map.keys(metadata) --
               [
                 :build_id,
                 :source,
                 :outcome,
                 :error_type,
                 :story_count,
                 :scenario_count,
                 :telemetry_span_context
               ] == []

      assert Map.keys(measurements) -- [:duration, :monotonic_time, :system_time] == []
      assert is_integer(metadata.build_id) and metadata.build_id > 0
      assert metadata.source in ["compile", "reload", "bundle"]
      assert is_reference(metadata.telemetry_span_context)

      if event == List.last(Telemetry.events()) do
        assert metadata.outcome in [:ok, :error]
        assert metadata.story_count == 2
        assert metadata.scenario_count == 2
      else
        refute Map.has_key?(metadata, :outcome)
      end
    end)

    assert fablebook_handlers_except(id) == before
  end

  defp assert_pair(
         [
           %{fablebook_handlers: start_handlers} = start_event,
           %{fablebook_handlers: stop_handlers} = stop_event
         ],
         outcome
       ) do
    assert start_event.event == [:fablebook, :catalog, :build, :start]
    assert stop_event.event == [:fablebook, :catalog, :build, :stop]
    assert start_event.metadata.build_id == stop_event.metadata.build_id
    assert start_event.metadata.build_id > 0

    assert start_event.metadata.telemetry_span_context ==
             stop_event.metadata.telemetry_span_context

    assert stop_event.metadata.outcome == outcome
    assert start_handlers == []
    assert stop_handlers == []

    Enum.each([start_event, stop_event], fn event ->
      assert Map.keys(event.metadata) --
               [
                 :build_id,
                 :source,
                 :outcome,
                 :error_type,
                 :story_count,
                 :scenario_count,
                 :telemetry_span_context
               ] == []

      assert Map.keys(event.measurements) -- [:duration, :monotonic_time, :system_time] == []
      assert is_integer(event.metadata.build_id) and event.metadata.build_id > 0
      assert event.metadata.source in ["compile", "reload", "bundle"]
      assert is_reference(event.metadata.telemetry_span_context)
    end)

    refute Map.has_key?(start_event.metadata, :outcome)
    refute Map.has_key?(start_event.metadata, :error_type)

    if outcome == :ok do
      assert is_integer(stop_event.metadata.story_count) and stop_event.metadata.story_count >= 0

      assert is_integer(stop_event.metadata.scenario_count) and
               stop_event.metadata.scenario_count >= 0

      refute Map.has_key?(stop_event.metadata, :error_type)
    else
      assert stop_event.metadata.error_type in Error.types()
      refute Map.has_key?(stop_event.metadata, :story_count)
      refute Map.has_key?(stop_event.metadata, :scenario_count)
    end
  end

  defp assert_pair(events, _outcome),
    do: flunk("expected one ordered start/stop pair, got: #{inspect(events)}")

  defp assert_event_parity!(observed_events) do
    assert MapSet.new(observed_events) == MapSet.new(Telemetry.events())
  end

  defp fablebook_handlers_except(handler_id) do
    :telemetry.list_handlers([:fablebook])
    |> Enum.reject(&(&1.id == handler_id))
  end

  defp drain_observed(acc \\ []) do
    receive do
      {:telemetry_observed, emitter, event, measurements, metadata, fablebook_handlers} ->
        drain_observed([
          %{
            emitter: emitter,
            event: event,
            measurements: measurements,
            metadata: metadata,
            fablebook_handlers: fablebook_handlers
          }
          | acc
        ])
    after
      0 -> Enum.reverse(acc)
    end
  end
end
