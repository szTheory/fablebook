defmodule Fablebook.CanvasLogTest do
  use ExUnit.Case, async: false
  use ExUnitProperties

  import StreamData

  alias Fablebook.CanvasLog

  setup_all do
    entry = CanvasLog.event("warm", %{"a" => [1, 2.5, nil]}, "scenario")
    CanvasLog.push([], entry)
    CanvasLog.text(entry)
    :ok
  end

  defp atom_count, do: :erlang.system_info(:atom_count)

  defp strings?(entry),
    do: entry |> Map.values() |> Enum.all?(&is_binary/1)

  defp assert_no_new_atoms(convert, input) do
    before_atoms = atom_count()
    convert.(input)
    assert atom_count() == before_atoms
  end

  test "event/3 builds a four-string entry and survives a non-binary name" do
    entry = CanvasLog.event("click", %{"a" => "b"}, "primary")

    assert %{kind: "event", name: "click", scenario: "primary", payload: payload} = entry
    assert payload =~ "\"a\""
    assert strings?(entry)

    assert %{name: "unknown"} = CanvasLog.event(:oops, %{}, "primary")
    assert %{name: "unknown"} = CanvasLog.event(nil, %{}, nil)
  end

  test "payloads are bounded to 4096 bytes and valid UTF-8" do
    assert CanvasLog.max_payload_bytes() == 4_096

    big = %{"k" => String.duplicate("é", 100_000)}
    %{payload: payload} = CanvasLog.event("big", big, "s")

    assert byte_size(payload) <= 4_096
    assert String.valid?(payload)

    %{payload: short} = CanvasLog.event("small", %{"k" => "v"}, "s")
    assert short == ~s(%{"k" => "v"})
  end

  test "navigation/2 and info/2 build bounded entries" do
    assert %{kind: "navigate", name: "/elsewhere"} = CanvasLog.navigation("/elsewhere", "s")

    long = String.duplicate("p", 1_000)
    assert byte_size(CanvasLog.navigation(long, "s").name) <= 256

    %{kind: "info", payload: payload} =
      CanvasLog.info({:surprise, String.duplicate("x", 50_000)}, "s")

    assert byte_size(payload) <= 4_096
  end

  test "push/2 keeps the newest 50 entries, newest last" do
    assert CanvasLog.max_entries() == 50

    log =
      Enum.reduce(1..60, [], fn n, acc ->
        CanvasLog.push(acc, CanvasLog.event("e#{n}", %{}, "s"))
      end)

    assert length(log) == 50
    assert hd(log).name == "e11"
    assert List.last(log).name == "e60"
  end

  test "valid_entry?/1 accepts only the four-string shape" do
    entry = CanvasLog.event("click", %{}, "s")

    assert CanvasLog.valid_entry?(entry)
    refute CanvasLog.valid_entry?(Map.put(entry, :extra, "x"))
    refute CanvasLog.valid_entry?(%{entry | name: :atom})
    refute CanvasLog.valid_entry?(Map.delete(entry, :scenario))
    refute CanvasLog.valid_entry?(%{entry | payload: String.duplicate("a", 5_000)})
    refute CanvasLog.valid_entry?("not a map")
  end

  test "text/1 words each kind" do
    assert CanvasLog.text(CanvasLog.event("go", %{}, "s")) == "Event recorded: go"
    assert CanvasLog.text(CanvasLog.navigation("/x", "s")) == "Would navigate to /x"
    assert CanvasLog.text(CanvasLog.info(:msg, "s")) == "Message ignored"
  end

  defp term_generator do
    tree(
      one_of([binary(max_length: 40), integer(), float(), boolean(), constant(nil)]),
      fn child ->
        one_of([
          list_of(child, max_length: 4),
          map_of(binary(max_length: 16), child, max_length: 4)
        ])
      end
    )
  end

  defp run_log(input) do
    {name, params, message} = input

    [
      CanvasLog.event(name, params, "s"),
      CanvasLog.navigation(name, "s"),
      CanvasLog.info(message, "s")
    ]
    |> Enum.reduce([], fn entry, log ->
      assert CanvasLog.valid_entry?(entry)
      assert strings?(entry)
      assert byte_size(entry.payload) <= 4_096
      CanvasLog.push(log, entry)
    end)
    |> then(&assert(length(&1) <= 50))
  end

  property "arbitrary names, params and messages allocate no atoms and stay bounded" do
    check all(
            name <- one_of([binary(max_length: 400), integer(), term_generator()]),
            params <- term_generator(),
            message <- term_generator(),
            max_runs: 150
          ) do
      assert_no_new_atoms(&run_log/1, {name, params, message})
    end
  end

  test "negative control: the helper detects an atom-creating converter" do
    unique = "fablebook_canvas_log_control_#{System.unique_integer([:positive])}"

    assert_raise ExUnit.AssertionError, fn ->
      assert_no_new_atoms(&String.to_atom/1, unique)
    end
  end
end
