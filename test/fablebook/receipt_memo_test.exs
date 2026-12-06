defmodule Fablebook.ReceiptMemoTest do
  use Fablebook.Test.TierSweepCase, async: false

  alias Fablebook.Test.DebuggerSettings
  alias Fablebook.Test.InstalledOtp
  alias Fablebook.Test.Memo
  alias Fablebook.Test.SweepEvidence
  alias Fablebook.Test.Work

  @marker "FABLEBOOK_OTP_INVENTORY_V2 "
  @cold_floor 1_000_000

  @altered_receipts [
    {"wrong lane", :receipt_lane},
    {"wrong lock digest", :receipt_lock_identity},
    {"duplicate beam", :receipt_beam_records},
    {"missing beam", :receipt_source_records},
    {"wrong total", :receipt_metrics},
    {"broken link", :receipt_links},
    {"bad footer", :receipt_footer}
  ]

  setup_all ctx do
    lines = ctx.graph.receipt_lines
    forget(lines)
    {accepted, cold} = Work.reductions(fn -> InstalledOtp.verify_receipt_lines!(lines) end)
    {:ok, lines: lines, accepted: accepted, cold: cold}
  end

  test "the cold call does the real verification and later calls are served once", ctx do
    assert ctx.cold >= @cold_floor

    {_, hit_one} = Work.reductions(fn -> InstalledOtp.verify_receipt_lines!(ctx.lines) end)
    {again, hit_two} = Work.reductions(fn -> InstalledOtp.verify_receipt_lines!(ctx.lines) end)

    assert again == ctx.accepted

    assert ctx.cold + hit_one + hit_two < ctx.cold * 1.5,
           "three calls spent #{ctx.cold + hit_one + hit_two} reductions, cold call #{ctx.cold}"

    assert stored(ctx.lines) == 1
  end

  test "a warm assert_receipt! costs less than two cold verifications", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    records = DebuggerSettings.records(ctx.graph.lane.name)
    check = fn -> DebuggerSettings.assert_receipt!(ctx.graph, evidence, records, ctx.lines) end

    check.()
    {ownership, spent} = Work.reductions(check)

    assert ownership.status == :verified
    assert ownership.receipt_sha256 == ctx.accepted.sha256

    assert spent < ctx.cold * 2,
           "assert_receipt! spent #{spent} reductions, cold verification #{ctx.cold}"
  end

  test "lock digests are loaded once per VM" do
    digests = SweepEvidence.lock_digests!()
    assert Map.keys(digests) == ["core", "floor"]

    {again, _spent} = Work.reductions(&SweepEvidence.lock_digests!/0)
    assert again == digests
    Work.assert_work_within(&SweepEvidence.lock_digests!/0, 1_000, floor: 0)

    assert_raise ExUnit.AssertionError, fn ->
      Work.assert_work_within(fn -> Work.burn(5_000) end, 1_000, floor: 0)
    end
  end

  test "the stored key is the tag, the content digest of the lines and the lock digests",
       ctx do
    key = key(ctx.lines)

    assert :ets.lookup(Memo, key) == [{key, ctx.accepted}]
    assert {:installed_receipt, Memo.digest(ctx.lines), SweepEvidence.lock_digests!()} == key
    assert stored(ctx.lines) == 1
  end

  test "an unrelated entry under the same tag does not change the count for the receipt",
       ctx do
    foreign = {:installed_receipt, :crypto.hash(:sha256, "other"), %{}}
    assert Memo.fetch(foreign, fn -> :other end) == :other
    on_exit(fn -> :ets.delete(Memo, foreign) end)

    assert InstalledOtp.verify_receipt_lines!(ctx.lines) == ctx.accepted
    assert stored(ctx.lines) == 1
    assert stored(ctx.lines) == stored_matching(Memo.digest(ctx.lines))
  end

  test "a rejection after the success is cached still raises with real work", ctx do
    forget(ctx.lines)
    wrong_lane = alter("wrong lane", ctx.lines, ctx.graph.lane.name)

    assert {:error, :receipt_lane, first} = reject(wrong_lane)
    assert first >= ctx.cold / 2

    assert {:ok, accepted, _} = accept(ctx.lines)
    assert accepted == ctx.accepted

    assert {:error, :receipt_lane, second} = reject(wrong_lane)
    assert second >= ctx.cold / 2

    assert {:ok, ^accepted, hit} = accept(ctx.lines)
    assert hit < ctx.cold / 2
    assert stored(ctx.lines) == 1
    assert stored(wrong_lane) == 0
  end

  for {kind, reason} <- @altered_receipts do
    test "altered receipt: #{kind} is rejected, never cached, and the original still passes",
         ctx do
      altered = alter(unquote(kind), ctx.lines, ctx.graph.lane.name)
      assert altered != ctx.lines

      assert {:error, unquote(reason), spent} = reject(altered)
      assert spent >= ctx.cold / 2, "rejected for #{spent} reductions, cold call #{ctx.cold}"
      assert stored(altered) == 0

      assert {:ok, accepted, _} = accept(ctx.lines)
      assert accepted == ctx.accepted
    end
  end

  test "a bad footer is rejected by the digest alone", ctx do
    altered = alter("bad footer", ctx.lines, ctx.graph.lane.name)

    error = assert_raise InstalledOtp.Error, fn -> InstalledOtp.verify_receipt_lines!(altered) end
    assert error.reason == :receipt_footer
    assert error.detail.count_mismatches == []
  end

  defp key(lines),
    do: {:installed_receipt, Memo.digest(lines), SweepEvidence.lock_digests!()}

  defp forget(lines), do: :ets.delete(Memo, key(lines))

  defp stored(lines), do: stored_matching(Memo.digest(lines))

  defp stored_matching(digest),
    do: :ets.select_count(Memo, [{{{:installed_receipt, digest, :_}, :_}, [], [true]}])

  defp accept(lines) do
    {result, spent} = Work.reductions(fn -> InstalledOtp.verify_receipt_lines!(lines) end)
    {:ok, result, spent}
  end

  defp reject(lines) do
    {result, spent} =
      Work.reductions(fn ->
        try do
          InstalledOtp.verify_receipt_lines!(lines)
        rescue
          error in InstalledOtp.Error -> {:rejected, error.reason}
        end
      end)

    case result do
      {:rejected, reason} -> {:error, reason, spent}
      accepted -> flunk("expected a rejection, got #{inspect(Map.keys(accepted))}")
    end
  end

  defp alter("wrong lane", lines, lane) do
    other = if lane == "core", do: "floor", else: "core"
    rewrite_settings_meta_receipt(lines, &Map.put(&1, "lane", other))
  end

  defp alter("wrong lock digest", lines, _lane) do
    rewrite_settings_meta_receipt(lines, &Map.put(&1, "lock_sha256", String.duplicate("0", 64)))
  end

  defp alter("duplicate beam", lines, _lane) do
    index = row_index(lines, "beam")

    resign(
      List.insert_at(lines, index, Enum.at(lines, index)),
      &Map.update!(&1, "beams", fn n -> n + 1 end)
    )
  end

  defp alter("missing beam", lines, _lane) do
    resign(
      List.delete_at(lines, row_index(lines, "beam")),
      &Map.update!(&1, "beams", fn n -> n - 1 end)
    )
  end

  defp alter("wrong total", lines, _lane) do
    index = row_index(lines, "metrics")
    resign(edit_row(lines, index, &Map.update!(&1, "beam_count", fn n -> n + 1 end)), & &1)
  end

  defp alter("broken link", lines, _lane) do
    index = row_index(lines, "active_module")
    resign(edit_row(lines, index, &Map.put(&1, "module", "fablebook_missing_module")), & &1)
  end

  defp alter("bad footer", lines, _lane) do
    {body, [footer]} = Enum.split(lines, -1)
    body ++ [encode(Map.put(decode(footer), "sha256", String.duplicate("0", 64)))]
  end

  defp row_index(lines, kind),
    do: Enum.find_index(lines, &String.contains?(&1, ~s("kind":"#{kind}")))

  defp edit_row(lines, index, fun),
    do: List.update_at(lines, index, &encode(fun.(decode(&1))))

  defp resign(lines, footer_fun) do
    {body, [footer]} = Enum.split(lines, -1)

    digest =
      body
      |> Enum.reduce(:crypto.hash_init(:sha256), fn line, context ->
        context |> :crypto.hash_update(line) |> :crypto.hash_update("\n")
      end)
      |> :crypto.hash_final()
      |> Base.encode16(case: :lower)

    body ++ [encode(footer |> decode() |> footer_fun.() |> Map.put("sha256", digest))]
  end

  defp decode(line), do: line |> String.replace_prefix(@marker, "") |> JSON.decode!()
  defp encode(row), do: @marker <> JSON.encode!(row)
end
