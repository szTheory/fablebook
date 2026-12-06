# usage (repository root): elixir .planning/phases/16-split-tiersweeptest/evidence/split.exs generate|verify --layout single|four
# Reads the pre-split file from git, slices it by AST line ranges and never reformats text.

defmodule Split do
  @pre_commit "2213dbfb8724450b58e22769335ae2452635b2fb"
  @pre_path "test/contract/tier_sweep_test.exs"
  @support_path "test/support/tier_sweep_support.ex"
  @module_first 1382
  @module_last 19360
  @self_read "test/contract/tier_sweep_test.exs"
  @self_read_new "test/support/tier_sweep_support.ex"
  @test_reads ~w(boundary_exclusions call_name_exclusions cn006_expected_matches_by_lane creator_audit
    creator_expected_lanes ct_make_audit ct_make_expected_mfas ct_make_source_by_lane
    debugger_active_modules debugger_audit debugger_baseline_active_modules
    debugger_expected_family_mfas debugger_explicit_roots debugger_remainder_guard_mfas
    debugger_selected_file_mfa elixir_apps escript_debug_exclusion escript_debug_mfa
    escript_debug_source_assertions_by_lane exclusions floor_roots leex_expected_mfas
    leex_source_assertions_by_lane logger_family_specs saved_settings_expected_exclusion_matches)

  def main(["generate", "--layout", layout]), do: generate(layout)
  def main(["verify", "--layout", layout]), do: verify(layout)
  def main(_), do: raise("usage: split.exs generate|verify --layout single|four")

  defp pre_source do
    {out, 0} = System.cmd("git", ["show", "#{@pre_commit}:#{@pre_path}"])
    out
  end

  defp layout!("single"), do: :single
  defp layout!("four"), do: :four
  defp layout!(other), do: raise("unknown layout #{other}")

  @saved_lines [7039, 7064, 7129, 8388, 8416, 8535]
  @remainder_lines [7368, 7484, 7611, 7799, 7838, 7918, 7927, 7994, 8072, 8144, 8175]
  @acceptance_lines [8593, 8685, 8852, 9137]

  @four [
    {"Fablebook.Contract.TierSweepSavedSettingsTest", "test/contract/tier_sweep_saved_settings_test.exs", 6,
     ~w(debugger_baseline_active_modules exclusions saved_settings_expected_exclusion_matches),
     ~w(BannedCalls DebuggerPendingOwnership DebuggerSettings InstalledOtp SweepEvidence)},
    {"Fablebook.Contract.TierSweepDebuggerRemainderTest", "test/contract/tier_sweep_debugger_remainder_test.exs", 11,
     ~w(debugger_remainder_guard_mfas exclusions), ~w(BannedCalls DebuggerSettings SweepEvidence)},
    {"Fablebook.Contract.TierSweepAcceptanceTest", "test/contract/tier_sweep_acceptance_test.exs", 4,
     ~w(debugger_active_modules debugger_audit debugger_expected_family_mfas debugger_explicit_roots
        debugger_selected_file_mfa escript_debug_exclusion escript_debug_mfa
        escript_debug_source_assertions_by_lane exclusions),
     ~w(BannedCalls DebuggerSettings SweepEvidence)},
    {"Fablebook.Contract.TierSweepExclusionsTest", "test/contract/tier_sweep_exclusions_test.exs", 55,
     ~w(boundary_exclusions call_name_exclusions cn006_expected_matches_by_lane creator_audit
        creator_expected_lanes ct_make_audit ct_make_expected_mfas ct_make_source_by_lane elixir_apps
        exclusions floor_roots leex_expected_mfas leex_source_assertions_by_lane logger_family_specs),
     ~w(BannedCalls GuardAggregateEvidencePaths GuardAggregateReconciliationEvidence InetsTraceCoreEvidence
        InetsTraceFloorEvidence InetsTraceIntegrationEvidence InstalledOtp SweepEvidence)}
  ]

  defp test_line(t), do: elem(t.expr, 1)[:line]

  defp group(tests) do
    saved = Enum.filter(tests, &(test_line(&1) in @saved_lines))
    remainder = Enum.filter(tests, &(test_line(&1) in @remainder_lines))
    acceptance = Enum.filter(tests, &(test_line(&1) in @acceptance_lines))
    taken = saved ++ remainder ++ acceptance
    exclusions = Enum.reject(tests, &(&1 in taken))
    [saved, remainder, acceptance, exclusions]
  end

  defp strip(ast),
    do: Macro.prewalk(ast, fn
      {a, _, c} -> {a, [], c}
      other -> other
    end)

  defp last_line(ast) do
    {_, max} =
      Macro.prewalk(ast, 0, fn
        {_, meta, _} = n, m when is_list(meta) ->
          lines =
            [
              meta[:line],
              meta[:end][:line],
              meta[:end_of_expression][:line],
              meta[:closing][:line]
            ]

          {n, Enum.max([m | Enum.reject(lines, &is_nil/1)])}

        n, m ->
          {n, m}
      end)

    max
  end

  def chunks(source, modname, first, last) do
    lines = String.split(source, "\n")
    ast = Code.string_to_quoted!(source, columns: true, token_metadata: true)
    top = case ast do
      {:__block__, _, top} -> top
      single -> [single]
    end

    body =
      Enum.find_value(top, fn
        {:defmodule, _, [{:__aliases__, _, parts}, [do: body]]} ->
          if Enum.join(parts, ".") == modname, do: body

        _ ->
          nil
      end)

    exprs = elem(body, 2)

    {chunks, next} =
      Enum.map_reduce(exprs, first + 1, fn expr, start ->
        stop = last_line(expr)
        text = lines |> Enum.slice((start - 1)..(stop - 1)) |> Enum.join("\n")
        {%{expr: expr, text: text, start: start, stop: stop}, stop + 1}
      end)

    trailing = lines |> Enum.slice((next - 1)..(last - 2)//1) |> Enum.reject(&(String.trim(&1) == ""))
    if trailing != [], do: raise("text after the last expression: #{inspect(trailing)}")

    Enum.each(chunks, fn c ->
      parsed = Code.string_to_quoted!(c.text)

      if strip(parsed) != strip(c.expr),
        do: raise("chunk #{c.start}-#{c.stop} does not re-parse to its expression")
    end)

    chunks
  end

  defp kind(%{expr: expr}) do
    case expr do
      {:use, _, _} -> :drop
      {:alias, _, _} -> :alias
      {:||, _, _} -> :drop
      {:setup_all, _, _} -> :setup_all
      {:@, _, [{:tag, _, _}]} -> :tag
      {:@, _, [{name, _, _}]} when name in [:moduletag, :doc, :describetag] -> raise("unexpected @#{name}")
      {:@, _, [{_, _, [_]}]} -> :attr
      {:defp, _, _} -> :helper
      {:test, _, _} -> :test
      other -> raise("unclassified expression: #{inspect(strip(other), limit: 5)}")
    end
  end

  defp classify(chunks) do
    {classified, pending} =
      Enum.map_reduce(chunks, [], fn c, tags ->
        case kind(c) do
          :tag -> {Map.put(c, :kind, :tag), [c | tags]}
          :test -> {Map.merge(c, %{kind: :test, tags: Enum.reverse(tags)}), []}
          k when tags != [] and k != :test -> raise("#{k} between @tag and its test at line #{c.start}")
          k -> {Map.put(c, :kind, k), tags}
        end
      end)

    if pending != [], do: raise("dangling @tag")
    Enum.reject(classified, &(&1.kind == :tag))
  end

  defp references(exprs) do
    {_, set} =
      Macro.prewalk(exprs, MapSet.new(), fn
        {:__aliases__, _, [first | _]} = n, acc when is_atom(first) -> {n, MapSet.put(acc, first)}
        n, acc -> {n, acc}
      end)

    set
  end

  defp attr_reads(exprs) do
    {_, set} =
      Macro.prewalk(exprs, MapSet.new(), fn
        {:@, _, [{name, _, ctx}]} = n, acc when is_atom(ctx) -> {n, MapSet.put(acc, name)}
        n, acc -> {n, acc}
      end)

    set
  end

  defp load do
    source = pre_source()
    all = classify(chunks(source, "Fablebook.Contract.TierSweepTest", @module_first, @module_last))
    lines = String.split(source, "\n")
    {source, lines, all}
  end

  defp aliases(all) do
    for %{kind: :alias, expr: {:alias, _, [{:__aliases__, _, parts}]}, text: text} <- all do
      {List.last(parts), "  " <> String.trim(text)}
    end
  end

  defp alias_lines(aliases, exprs) do
    refs = references(exprs)
    for {short, line} <- aliases, short in refs, do: line
  end

  defp first_start(%{tags: [first | _]}), do: first.start
  defp first_start(c), do: c.start

  def coverage(all) do
    kept = Enum.count(all, &(&1.kind in [:attr, :helper, :test]))
    dropped = length(all) - kept
    IO.puts("coverage: #{length(all)} chunks, #{kept} moved or kept, #{dropped} dropped, no gap, no overlap")
  end

  defp build(layout) when layout in [:single, :four] do
    {source, lines, all} = load()

    contiguous =
      all |> Enum.map(&{first_start(&1), &1.stop}) |> Enum.chunk_every(2, 1, :discard) |> Enum.all?(fn [{_, a}, {b, _}] -> b == a + 1 end)

    unless contiguous, do: raise("chunks are not contiguous")
    coverage(all)

    helpers = Enum.filter(all, &(&1.kind == :helper))
    attrs = Enum.filter(all, &(&1.kind == :attr))
    tests = Enum.filter(all, &(&1.kind == :test))
    setup = Enum.find(all, &(&1.kind == :setup_all))
    IO.puts("helpers: #{length(helpers)}, attributes: #{length(attrs)}, tests: #{length(tests)}")

    test_exprs = for t <- tests, e <- Enum.map(t.tags, & &1.expr) ++ [t.expr], do: e
    reads = test_exprs |> attr_reads() |> Enum.map(&Atom.to_string/1) |> Enum.sort()

    if reads != Enum.sort(@test_reads),
      do: raise("attribute reads differ: #{inspect(reads -- @test_reads)} / #{inspect(@test_reads -- reads)}")

    aliases = aliases(all)

    support_alias_lines =
      alias_lines(aliases, Enum.map(helpers ++ attrs, & &1.expr) ++ [setup.expr])

    support_chunks = Enum.filter(all, &(&1.kind in [:attr, :helper]))
    last_attr = attrs |> List.last() |> Map.fetch!(:stop)

    helper_text = fn c ->
      {pre, [code | rest]} = c.text |> String.split("\n") |> Enum.split_while(&(String.trim(&1) == "" or String.starts_with?(String.trim_leading(&1), "#")))

      cond do
        String.starts_with?(code, "  defp ") ->
          Enum.join(pre ++ ["  def " <> String.replace_prefix(code, "  defp ", "") | rest], "\n")

        true -> raise("helper chunk at line #{c.start} does not start with defp")
      end
    end

    self_reads = Enum.count(support_chunks, &String.contains?(&1.text, @self_read))
    if self_reads != 1, do: raise("expected exactly one self-read chunk, found #{self_reads}")

    emit = fn c ->
      text = if c.kind == :helper, do: helper_text.(c), else: c.text
      String.replace(text, @self_read, @self_read_new)
    end

    accessors =
      @test_reads |> Enum.map(&"  def attribute(:#{&1}), do: @#{&1}") |> Enum.join("\n")

    setup_body =
      case setup.expr do
        {:setup_all, _, [[do: {:__block__, _, stmts}]]} -> stmts
        _ -> raise("unexpected setup_all shape")
      end

    setup_lines = Enum.slice(String.split(setup.text, "\n"), 0..-1//1)
    [_, _ | _] = setup_body
    inner = setup_lines |> Enum.reject(&(String.trim(&1) == "")) |> then(&Enum.slice(&1, 1..-2//1))
    {inner_stmts, [ok_line]} = Enum.split(inner, length(inner) - 1)
    unless String.trim(ok_line) == "{:ok, graph: graph}", do: raise("setup_all tail changed: #{ok_line}")

    setup_graph =
      "  def setup_graph do\n" <> Enum.join(inner_stmts, "\n") <> "\n    graph\n  end"

    {compile_chunks, rest_chunks} = Enum.split_with(support_chunks, &match?(%{expr: {:@, _, [{:compile, _, _}]}}, &1))
    [compile] = compile_chunks
    _ = rest_chunks

    body =
      Enum.map_join(support_chunks, "\n", fn c ->
        extra =
          cond do
            c == compile -> "\n  @compile {:no_warn_undefined, Fablebook.Credo.BannedCalls}"
            c.stop == last_attr -> "\n\n" <> accessors <> "\n\n" <> setup_graph
            true -> ""
          end

        emit.(c) <> extra
      end)

    support =
      "defmodule Fablebook.Test.TierSweepSupport do\n  @moduledoc false\n\n  import ExUnit.Assertions\n  import ExUnit.Callbacks, only: [on_exit: 1]\n\n" <>
        Enum.join(support_alias_lines, "\n") <> "\n" <> body <> "\nend\n"

    test_alias_lines = alias_lines(aliases, test_exprs)
    attr_lines = @test_reads |> Enum.sort() |> Enum.map(&"  @#{&1} TierSweepSupport.attribute(:#{&1})")

    test_body = Enum.map_join(tests, "\n", &test_text/1)

    test_module =
      "defmodule Fablebook.Contract.TierSweepTest do\n  use Fablebook.Test.TierSweepCase, async: false\n\n" <>
        Enum.join(test_alias_lines ++ ["  alias Fablebook.Test.TierSweepSupport"], "\n") <>
        "\n\n" <> Enum.join(attr_lines, "\n") <> "\n" <> test_body <> "\nend\n"

    four_files =
      if layout == :four do
        for {{modname, path, count, expected_attrs, expected_aliases}, mod_tests} <-
              Enum.zip(@four, group(tests)) do
          exprs = for t <- mod_tests, e <- Enum.map(t.tags, & &1.expr) ++ [t.expr], do: e
          attrs_read = exprs |> attr_reads() |> Enum.map(&Atom.to_string/1) |> Enum.sort()
          alias_names = Enum.sort(for {short, _} <- aliases, short in references(exprs), do: Atom.to_string(short))

          if length(mod_tests) != count, do: raise("#{modname} has #{length(mod_tests)} tests, expected #{count}")
          if attrs_read != Enum.sort(expected_attrs), do: raise("#{modname} attributes #{inspect(attrs_read)}")
          if alias_names != Enum.sort(expected_aliases), do: raise("#{modname} aliases #{inspect(alias_names)}")

          alias_lines = alias_lines(aliases, exprs) ++ ["  alias Fablebook.Test.TierSweepSupport"]
          attr_lines = Enum.map(attrs_read, &"  @#{&1} TierSweepSupport.attribute(:#{&1})")
          body = Enum.map_join(mod_tests, "\n", &test_text/1)

          {path,
           "defmodule #{modname} do\n  use Fablebook.Test.TierSweepCase, async: false\n\n" <>
             Enum.join(alias_lines, "\n") <> "\n\n" <> Enum.join(attr_lines, "\n") <> "\n" <> body <> "\nend\n"}
        end
      else
        []
      end

    pre_lines = lines
    head = pre_lines |> select(60..423) |> Kernel.++(select(pre_lines, 663..840)) |> Kernel.++(select(pre_lines, 1104..(@module_first - 1)))
    tail = select(pre_lines, (@module_last + 1)..length(pre_lines))
    _ = source

    test_file =
      case layout do
        :single -> Enum.join(head, "\n") <> "\n" <> test_module <> Enum.join(tail, "\n")
        :four -> Enum.join(head, "\n") <> "\n" <> Enum.join(tail, "\n")
      end

    %{support: support, test_file: test_file, tests: tests, four_files: four_files}
  end

  defp test_text(t),
    do: Enum.map_join(t.tags, "\n", & &1.text) |> then(&(&1 <> if(t.tags == [], do: "", else: "\n") <> t.text))

  defp select(lines, range), do: Enum.slice(lines, (range.first - 1)..(range.last - 1))

  defp generate(layout) do
    layout = layout!(layout)
    %{support: support, test_file: test_file, four_files: four_files} = build(layout)
    File.write!(@support_path, support)
    File.write!(@pre_path, test_file)
    Enum.each(four_files, fn {path, text} -> File.write!(path, text) end)

    {_, 0} =
      System.cmd("mix", ["format", @support_path, @pre_path | Enum.map(four_files, &elem(&1, 0))],
        env: [{"MIX_ENV", "test"}],
        into: IO.stream()
      )

    IO.puts("generated #{@support_path} and #{@pre_path}")
  end

  defp units(source, modname) do
    ast = Code.string_to_quoted!(source, columns: true, token_metadata: true)
    top = case ast do
      {:__block__, _, top} -> top
      single -> [single]
    end

    mod =
      Enum.find(top, fn
        {:defmodule, _, [{:__aliases__, _, parts}, _]} -> Enum.join(parts, ".") == modname
        _ -> false
      end)

    first = elem(mod, 1)[:line]
    last = last_line(mod)
    all = classify(chunks(source, modname, first, last))

    for %{kind: :test} = t <- all, into: %{} do
      name = t.expr |> elem(2) |> hd()
      text = Enum.map_join(t.tags, "\n", & &1.text) |> then(&(&1 <> if(t.tags == [], do: "", else: "\n") <> t.text))
      {name, String.trim(text, "\n")}
    end
  end

  defp verify(layout) do
    layout = layout!(layout)
    {_, _, all} = load()
    coverage(all)
    pre = units(pre_source(), "Fablebook.Contract.TierSweepTest")

    now =
      case layout do
        :single ->
          units(File.read!(@pre_path), "Fablebook.Contract.TierSweepTest")

        :four ->
          Enum.reduce(@four, %{}, fn {modname, path, count, _, _}, acc ->
            mod_units = units(File.read!(path), modname)
            IO.puts("#{modname}: #{map_size(mod_units)} tests")
            if map_size(mod_units) != count, do: raise("#{modname} membership #{map_size(mod_units)} != #{count}")
            if Map.keys(mod_units) -- Map.keys(pre) != [], do: raise("#{modname} has unknown tests")
            if Enum.any?(Map.keys(mod_units), &Map.has_key?(acc, &1)), do: raise("#{modname} repeats a test")
            Map.merge(acc, mod_units)
          end)
      end

    if Map.keys(pre) |> Enum.sort() != Map.keys(now) |> Enum.sort(),
      do: raise("test names differ for layout #{layout}")

    same = Enum.count(pre, fn {name, text} -> now[name] == text end)
    IO.puts("#{same}/#{map_size(pre)} text-identical")
    if same != map_size(pre), do: System.halt(1)

    support = File.read!(@support_path)
    tables = ["@call_name_exclusions [", "@exclusions [", "@boundary_exclusions [", "@call_name_lane_specific [", "@boundary_lane_specific ["]
    missing = Enum.reject(tables, &String.contains?(support, &1))
    if missing != [], do: raise("exclusion tables missing from the support file: #{inspect(missing)}")
    IO.puts("exclusion tables present in the support file")
  end
end

Split.main(System.argv())
