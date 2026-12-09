defmodule Fablebook.ZzReceiptCostProbeTest do
  use Fablebook.Test.TierSweepCase, async: false

  alias Fablebook.Test.DebuggerSettings
  alias Fablebook.Test.InstalledOtp
  alias Fablebook.Test.SweepEvidence
  alias Fablebook.Test.Work

  @moduletag timeout: 600_000

  test "receipt cost", %{graph: graph} do
    lines = graph.receipt_lines
    lane = graph.lane.name
    row = fn fields -> IO.puts("COSTLINE\t" <> Enum.join(fields, "\t")) end

    measure = fn op, call, fun ->
      started = System.monotonic_time(:microsecond)
      {result, reductions} = Work.reductions(fun)
      seconds = Float.round((System.monotonic_time(:microsecond) - started) / 1_000_000, 3)
      row.([op, call, seconds, reductions])
      result
    end

    row.(["header", lane, length(lines)])

    for call <- 1..3 do
      measure.("verify_receipt_lines", call, fn -> InstalledOtp.verify_receipt_lines!(lines) end)
    end

    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    records = DebuggerSettings.records(lane)

    for call <- 1..3 do
      measure.("assert_receipt", call, fn ->
        DebuggerSettings.assert_receipt!(graph, evidence, records, lines)
      end)
    end

    other_lane = if lane == "core", do: "floor", else: "core"
    wrong = rewrite_settings_meta_receipt(lines, &Map.put(&1, "lane", other_lane))

    for call <- 1..2 do
      measure.("rejected_wrong_lane", call, fn ->
        try do
          InstalledOtp.verify_receipt_lines!(wrong)
          :not_raised
        rescue
          error -> error.__struct__
        end
      end)
      |> then(&row.(["raised", call, inspect(&1)]))
    end
  end
end
