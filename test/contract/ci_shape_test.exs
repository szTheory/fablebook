defmodule Fablebook.Contract.CiShapeTest do
  use ExUnit.Case, async: true

  @workflows ~w(ci.yml release-please.yml hex-publish.yml)
  @github_files ~w(
    workflows/ci.yml
    workflows/release-please.yml
    workflows/hex-publish.yml
    actions/setup/action.yml
    zizmor.yml
  )
  @node_jobs ~w(e2e nightly)
  @schedule_only ~w(ci-health)
  @allowed_reusable %{"release-please.yml" => "./.github/workflows/hex-publish.yml"}
  @ci_test_step "test --warnings-as-errors --include prod_guard --include release"
  @allowed_excludes [:prod_guard, :release, :git_diff, :floor, :core]

  @base "test/fixtures/ci_shape/base.yml"
  @sha "3d3c42e5aac5ba805825da76410c181273ba90b1"
  @long_line "# " <> String.duplicate("x", 120)
  @padding String.duplicate("#\n", 250)
  @extra_job "\njobs:\n  JOB:\n    runs-on: ubuntu-24.04\n    timeout-minutes: 5\n    steps:\n      - run: echo ok\n"
  @gate_needs "    needs: [core, nightly]\n"
  @nightly_if "    if: github.event.schedule == '17 3 * * *' || startsWith(github.head_ref, 'release-please--')\n"
  @smoke "      - run: bin/smoke_consumer --path .\n"
  @ci_gate_env [
    "env:",
    "NEEDS: ${{ toJSON(needs) }}",
    "HEAD_REF: ${{ github.head_ref }}"
  ]
  @ci_gate_script [
    "echo \"$NEEDS\" | jq -e --arg ref \"$HEAD_REF\" 'to_entries | all(",
    ".value.result == \"success\" or",
    "(.key == \"nightly\" and .value.result == \"skipped\" and ($ref | startswith(\"release-please--\") | not)))'"
  ]

  @core_partitions ~r/\Arun: mix ci --partitions ([2-9]|[1-9]\d)\z/
  @floor_step ~r/\Arun: mix test --warnings-as-errors --include prod_guard(?: --partitions ([2-9]|[1-9]\d))?\z/
  @partition_env "MIX_TEST_PARTITION: ${{ matrix.partition }}"
  @core_step "      - run: mix ci\n"
  @core_matrix "    strategy:\n      fail-fast: false\n      matrix:\n        partition: [1, 2, 3, 4]\n    env:\n      MIX_TEST_PARTITION: ${{ matrix.partition }}\n"

  @mutations [
    {:tab, "ci.yml", "name: ci\n", "name:\tci\n"},
    {:anchor, "ci.yml", "permissions:\n", "permissions: &perms\n"},
    {:anchor, "ci.yml", "    runs-on: ubuntu-24.04\n    timeout-minutes: 30\n",
     "    runs-on: *runner\n    timeout-minutes: 30\n"},
    {:merge_key, "ci.yml", "permissions:\n", "permissions:\n  <<: {}\n"},
    {:workflow_call, "ci.yml", "  pull_request:\n", "  pull_request:\n  workflow_call:\n"},
    {:reusable, "ci.yml", "./.github/actions/setup", "./.github/workflows/hex-publish.yml"},
    {:reusable, "release-please.yml", "./.github/workflows/hex-publish.yml",
     "./.github/workflows/other.yml"},
    {:line_length, "ci.yml", "name: ci\n", "name: ci\n#{@long_line}\n"},
    {:ci_lines, "ci.yml", "name: ci\n", "name: ci\n" <> @padding},
    {:action_lines, "action.yml", "name: setup\n",
     "name: setup\n" <> String.duplicate("#\n", 60)},
    {:no_timeout, "ci.yml", "    timeout-minutes: 15\n", ""},
    {:timeout_not_literal, "ci.yml", "    timeout-minutes: 15\n",
     "    timeout-minutes: ${{ inputs.t }}\n"},
    {:unpinned_uses, "ci.yml", "actions/checkout@#{@sha}", "actions/checkout@v7"},
    {:unpinned_uses, "ci.yml", "actions/checkout@#{@sha}", "actions/checkout@3d3c42e"},
    {:unpinned_uses, "action.yml", "erlef/setup-beam@", "erlef/setup-beam@main # "},
    {:unpinned_image, "ci.yml", "    timeout-minutes: 15\n",
     "    timeout-minutes: 15\n    container: elixir:1.20\n"},
    {:paths_filter, "ci.yml", "  pull_request:\n", "  pull_request:\n    paths: [lib]\n"},
    {:paths_filter, "ci.yml", "  pull_request:\n", "  pull_request:\n    paths-ignore: [docs]\n"},
    {:ci_gate_count, "release-please.yml", "\njobs:\n",
     String.replace(@extra_job, "JOB", "ci-gate")},
    {:ci_gate_count, "ci.yml", "  ci-gate:\n", "  gate:\n"},
    {:ci_gate_always, "ci.yml", "    if: always()\n", "    if: success()\n"},
    {:ci_gate_strategy, "ci.yml", @gate_needs,
     @gate_needs <> "    strategy:\n      matrix:\n        n: [1]\n"},
    {:ci_gate_needs, "ci.yml", @gate_needs, "    needs: [core]\n"},
    {:ci_gate_needs, "ci.yml", @gate_needs, "    needs: [core, nightly, ci-health]\n"},
    {:ci_gate_step, "ci.yml", "${{ toJSON(needs) }}", "${{ needs.core.result }}"},
    {:ci_gate_step, "ci.yml", "jq -e ", "jq "},
    {:ci_gate_step, "ci.yml", "to_entries | all(", "to_entries | any("},
    {:ci_gate_step, "ci.yml", "to_entries | all(\n",
     "to_entries | all(\n            #' | cat; echo '\n"},
    {:ci_gate_step, "ci.yml", "to_entries | all(",
     "to_entries |\n            map(select(.key == \"core\")) | all("},
    {:ci_gate_step, "ci.yml", "(.key == \"nightly\" and", "(.key == \"nightly\" or"},
    {:ci_gate_step, "ci.yml", "($ref | startswith(\"release-please--\") | not)",
     "(true or\n             ($ref | startswith(\"release-please--\") | not))"},
    {:ci_gate_step, "ci.yml", "HEAD_REF: ${{ github.head_ref }}",
     "HEAD_REF: ${{ github.ref_name }}"},
    {:ci_gate_step, "ci.yml", Enum.join(@ci_gate_script, "\n            "),
     "# jq -e nightly release-please--\n          true"},
    {:bypass, "ci.yml", "    timeout-minutes: 15\n",
     "    timeout-minutes: 15\n    continue-on-error: true\n"},
    {:bypass, "ci.yml", @smoke, "      - run: bin/smoke_consumer --path . || true\n"},
    {:bypass, "ci.yml", @smoke, "      - run: bin/smoke_consumer --path . || :\n"},
    {:bypass, "ci.yml", @smoke, "      - run: set +e; bin/smoke_consumer --path .\n"},
    {:bypass, "ci.yml", @nightly_if, "    if: false\n"},
    {:bypass, "ci.yml", @nightly_if, "    if: ${{ false }}\n"},
    {:core_mix_ci, "ci.yml", "      - run: mix ci\n", "      - run: mix test\n"},
    {:core_mix_ci, "ci.yml", @core_step, "      - run: mix test --partitions 4\n"},
    {:core_mix_ci, "ci.yml", @core_step, "      - run: mix ci --partitions 1\n"},
    {:core_mix_ci, "ci.yml", @core_step, "      - run: mix ci --partitions 4 --exclude slow\n"},
    {:core_mix_ci, "ci.yml", @core_step, "      - run: mix ci --only tier_sweep\n"},
    {:core_mix_ci, "ci.yml", @core_step, "      - run: mix ci -- --partitions 4\n"},
    {:core_mix_ci, "ci.yml", @core_step, "      - run: mix ci --partitions 4x\n"},
    {:core_mix_ci, "ci.yml", @core_step, "      - run: mix ci --partitions 04\n"},
    {:core_mix_ci, "ci.yml", @core_step, "      - run: mix ci --partitions 100\n"},
    {:core_mix_ci, "ci.yml", @core_step, ""},
    {:core_partition_matrix, "ci.yml", @core_step, "      - run: mix ci --partitions 4\n"},
    {:core_fetch_depth, "ci.yml", "          fetch-depth: 0\n", ""},
    {:event_before, "ci.yml", "  EVENT_BEFORE: ${{ github.event.before }}\n", "  OTHER: x\n"},
    {:ci_health_shape, "ci.yml", "      - run: mix test test/contract/ci_shape_test.exs\n",
     "      - run: mix test\n"},
    {:ci_health_failure, "ci.yml",
     "      - if: failure()\n        run: bin/ci_health --file-regression ci-health",
     "      - run: bin/ci_health --file-regression ci-health"},
    {:nightly_failure, "ci.yml",
     "      - if: failure()\n        run: bin/ci_health --file-regression nightly",
     "      - run: bin/ci_health --file-regression nightly"},
    {:node, "ci.yml", "      - run: mix ci\n",
     "      - run: mix ci\n      - run: npx playwright test\n"},
    {:phase_name, "ci.yml", "name: ci\n", "name: ci phase 1\n"},
    {:phase_name, "release-please.yml", "\njobs:\n",
     String.replace(@extra_job, "JOB", "verify-phase2")}
  ]

  @matrix_controls [
    {"matrix of three", matrix: ["partition: [1, 2, 3]"]},
    {"matrix of five", matrix: ["partition: [1, 2, 3, 4, 5]"]},
    {"descending matrix", matrix: ["partition: [4, 3, 2, 1]"]},
    {"matrix without spaces", matrix: ["partition: [1,2,3,4]"]},
    {"no env line", partition_env: false},
    {"env reads another matrix key", partition_env: "MIX_TEST_PARTITION: ${{ matrix.other }}"},
    {"exclude line", matrix: ["partition: [1, 2, 3, 4]", "exclude: []"]},
    {"include line", matrix: ["partition: [1, 2, 3, 4]", "include: []"]},
    {"job level if", job_extra: ["if: github.event_name == 'push'"]},
    {"step level if", step_if: "github.event_name == 'push'"},
    {"extra partition entry", matrix: ["partition: [1, 2, 3, 4]", "- partition: 3"]},
    {"scalar partition", matrix: ["partition: 4"]},
    {"block list partition", matrix: ["partition:", "  - 1", "  - 2", "  - 3", "  - 4"]},
    {"stray list without the flag", partitions: nil, matrix: ["partition: [1, 2, 3, 4]"]},
    {"duplicated test step", duplicate: true},
    {"duplicated bare test step", partitions: nil, duplicate: true},
    {"if on one of two test steps", duplicate: true, duplicate_if: "github.event_name == 'push'"},
    {"constant partition env", env_extra: ["MIX_TEST_PARTITION: 1"]},
    {"leg name without the job id", name: "leg ${{ matrix.partition }}"}
  ]
  @floor_step_controls [
    "mix test",
    "mix test --warnings-as-errors",
    "mix test --warnings-as-errors --include prod_guard --partitions 1",
    "mix test --warnings-as-errors --include prod_guard --partitions 4x",
    "mix test --warnings-as-errors --include prod_guard --exclude slow"
  ]
  @accepted_shapes [
    {"core of two legs", [partitions: 2], nil},
    {"core of four legs", [partitions: 4], nil},
    {"core of ten legs", [partitions: 10], nil},
    {"bare floor", [], []},
    {"floor of four legs", [], [partitions: 4]},
    {"core and floor of four legs", [partitions: 4], [partitions: 4]},
    {"core and floor in the shape Phase 17 will write", [partitions: 4, gated: true, name: :leg],
     [partitions: 4, gated: true, name: :leg]}
  ]

  @lint_job """
    lint:
      runs-on: ubuntu-24.04
      timeout-minutes: 10
      steps:
        - uses: actions/checkout@#{@sha} # v7.0.1
          with:
            persist-credentials: false
        - uses: ./.github/actions/setup
        - run: MIX_ENV=test mix format --check-formatted
        - run: MIX_ENV=test mix compile --warnings-as-errors
        - run: MIX_ENV=test mix credo --strict
        - run: MIX_ENV=test mix xref graph --format cycles --label compile-connected --fail-above 0
  """
  @lint_prefix ~S"\A(?:- )?(?:run:\s*)?(?:[A-Za-z_][A-Za-z0-9_]*=\S*\s+)*"
  @lint_commands [
    {"format", ~S"mix format --check-formatted(?:\s|\z)"},
    {"compile", ~S"mix compile(?=\s)(?=.*\s--warnings-as-errors(?:\s|\z))"},
    {"credo", ~S"mix credo(?=\s)(?=.*\s--strict(?:\s|\z))"},
    {"xref",
     ~S"mix xref graph(?=.*\s--format cycles(?:\s|\z))" <>
       ~S"(?=.*\s--fail-above 0(?:\s|\z))"}
  ]
  @lint_controls [
    {"well-formed lint job passes", nil, :none},
    {"lint in a block list of gate needs passes", nil, :needs_block},
    {"lint last in the gate needs passes", nil, :needs_last},
    {"lint missing from the gate flow list", :ci_gate_needs, :drop_needs_flow},
    {"lint missing from the gate block list", :ci_gate_needs, :drop_needs_block},
    {"gate needs names lint without a lint job", :ci_gate_needs, :drop_job},
    {"lint without a timeout", :no_timeout, :no_timeout},
    {"lint with a non-literal timeout", :timeout_not_literal, :timeout_expression},
    {"lint with an unpinned action", :unpinned_uses, :unpin},
    {"lint with a job level if", :lint_if, {:add_key, "    if: github.event_name == 'push'"}},
    {"lint with a needs key", :lint_needs, {:add_key, "    needs: [core]"}},
    {"lint without the format check", :lint_command, {:drop_command, "mix format"}},
    {"lint without compile warnings as errors", :lint_command, {:drop_command, "mix compile"}},
    {"lint without credo strict", :lint_command, {:drop_command, "mix credo"}},
    {"lint without the xref cycles check", :lint_command, {:drop_command, "mix xref"}},
    {"lint with continue on error", :bypass, {:add_key, "    continue-on-error: true"}},
    {"gate script tolerating a skipped lint", :ci_gate_step, :tolerate_skipped_lint}
  ]

  test "the real .github workflows and setup action pass every rule" do
    assert workflow_violations(real_files()) == []
  end

  test "the base fixture passes every rule" do
    assert workflow_violations(base_files()) == []
  end

  test "gate env key order does not change the verdict" do
    for files <- [base_files(), real_files()] do
      original = files["ci.yml"]
      from = "NEEDS: ${{ toJSON(needs) }}\n          HEAD_REF: ${{ github.head_ref }}"
      to = "HEAD_REF: ${{ github.head_ref }}\n          NEEDS: ${{ toJSON(needs) }}"
      mutated = String.replace(original, from, to, global: false)

      assert mutated != original
      assert workflow_violations(Map.put(files, "ci.yml", mutated)) == []
    end
  end

  test "gate comments and blank lines do not change the verdict" do
    for files <- [base_files(), real_files()] do
      original = files["ci.yml"]
      from = "        run: |\n          echo \"$NEEDS\""

      to =
        "        # gate policy\n        run: |\n          # required results\n\n          echo \"$NEEDS\""

      mutated = String.replace(original, from, to, global: false)

      assert mutated != original
      assert workflow_violations(Map.put(files, "ci.yml", mutated)) == []
    end
  end

  test "a partitioned core command with a complete matrix passes" do
    files =
      Map.update!(base_files(), "ci.yml", fn text ->
        text
        |> String.replace(@core_step, "      - run: mix ci --partitions 4\n", global: false)
        |> String.replace(
          "    timeout-minutes: 15\n",
          "    timeout-minutes: 15\n" <> @core_matrix,
          global: false
        )
      end)

    assert workflow_violations(files) == []
  end

  test "a partitioned mix test command still fails the core rule" do
    files =
      Map.update!(
        base_files(),
        "ci.yml",
        &String.replace(&1, @core_step, "      - run: mix test --partitions 4\n", global: false)
      )

    assert fired(files) == [:core_mix_ci]
  end

  for {{rule, target, from, to}, i} <- Enum.with_index(@mutations, 1) do
    @tag rule: rule, target: target, from: from, to: to
    test "mutation #{i} of #{target} fires exactly #{rule}", tags do
      files = base_files()
      original = Map.fetch!(files, tags.target)
      mutated = String.replace(original, tags.from, tags.to, global: false)

      assert mutated != original
      assert files |> Map.put(tags.target, mutated) |> fired() == [tags.rule]
    end
  end

  for {{label, opts}, i} <- Enum.with_index(@matrix_controls, 1),
      {id, rule} <- [{"core", :core_partition_matrix}, {"floor", :floor_partition_matrix}] do
    @tag control: {id, rule, opts}
    test "matrix control #{i} (#{label}) of #{id} fires exactly its matrix rule", %{
      control: {id, rule, opts}
    } do
      files = control_files(id, Keyword.merge([partitions: 4], opts))

      assert fired(files) == [rule]
    end
  end

  for {command, i} <- Enum.with_index(@floor_step_controls, 1) do
    @tag command: command
    test "floor step control #{i} fires exactly floor_test_step", %{command: command} do
      assert fired(ci_files([], command: command)) == [:floor_test_step]
    end
  end

  for {label, core, floor} <- @accepted_shapes do
    @tag shape: {core, floor}
    test "accepted shape passes: #{label}", %{shape: {core, floor}} do
      assert workflow_violations(ci_files(core, floor)) == []
    end
  end

  test "the real ci.yml keeps core, floor and ci-gate resolvable as required checks" do
    jobs = jobs(real_files()["ci.yml"])
    {_, gate} = List.keyfind(jobs, "ci-gate", 0, {"ci-gate", []})

    assert Enum.all?(~w(core floor ci-gate), &List.keymember?(jobs, &1, 0))
    assert Enum.all?(~w(core floor), &(&1 in needs(gate)))
  end

  test "Node tooling inside an allowlisted job passes" do
    files =
      Map.update!(
        base_files(),
        "ci.yml",
        &String.replace(&1, @smoke, @smoke <> "      - run: npm ci\n")
      )

    assert workflow_violations(files) == []
  end

  test "p50 is not a phase name" do
    files =
      Map.update!(base_files(), "ci.yml", &String.replace(&1, "name: ci\n", "name: ci p50\n"))

    assert workflow_violations(files) == []
  end

  test "the real .github tree holds exactly the allowed files" do
    {out, 0} = System.cmd("git", ~w(ls-files -z --cached --others --exclude-standard -- .github))

    files =
      out
      |> String.split("\0", trim: true)
      |> Enum.map(&String.replace_prefix(&1, ".github/", ""))

    assert inventory_violations(files) == []
  end

  test "a fourth workflow fails the inventory" do
    assert [{:github_files, _, _}] = inventory_violations(@github_files ++ ["workflows/e2e.yml"])
  end

  test "an extra file under .github/actions fails the inventory" do
    assert [{:github_files, _, _}] =
             inventory_violations(@github_files ++ ["actions/other/action.yml"])
  end

  test "a JavaScript file under .github fails the inventory" do
    assert [{:github_files, _, _}] =
             inventory_violations(@github_files ++ ["actions/setup/index.js"])
  end

  test "a package.json under .github fails the inventory" do
    assert [{:github_files, _, _}] = inventory_violations(@github_files ++ ["package.json"])
  end

  test "the real mix config and ExUnit configuration pin the test wiring" do
    config = Mix.Project.config()
    task_names = if File.dir?("lib/mix/tasks"), do: File.ls!("lib/mix/tasks"), else: []

    assert wiring_violations(
             config,
             ExUnit.configuration(),
             ci?(),
             System.get_env("FABLEBOOK_FLOOR") != nil
           ) == []

    assert Enum.filter(task_names, &phase?/1) == []
  end

  test "a ci alias without its exact test step fails" do
    config = put_alias(wiring_config(), :ci, ["format --check-formatted", "test"])

    assert fired_wiring(config) == [:ci_alias]
  end

  test "a phase-numbered alias name fails" do
    config = put_alias(wiring_config(), :"verify.phase1", ["test"])

    assert fired_wiring(config) == [:phase_name]
  end

  test "an ignore filter that ignores a contract test fails" do
    config =
      Keyword.put(wiring_config(), :test_ignore_filters, [&String.starts_with?(&1, "test/")])

    assert fired_wiring(config) == [:ignore_filters]
  end

  test "an ignore filter that ignores a planning test fails" do
    config =
      Keyword.put(wiring_config(), :test_ignore_filters, ["test/fixtures/x.ex", ~r/planning/])

    assert fired_wiring(config) == [:ignore_filters]
  end

  test "an ignore filter that stops ignoring fixtures fails" do
    config = Keyword.put(wiring_config(), :test_ignore_filters, [])

    assert fired_wiring(config) == [:ignore_filters]
  end

  test "test_paths, test_pattern and test_load_filters overrides fail" do
    for key <- [:test_paths, :test_pattern, :test_load_filters] do
      assert fired_wiring(Keyword.put(wiring_config(), key, ["x"])) == [:test_path_override]
    end
  end

  test "an ExUnit exclude outside the allowed tags fails" do
    assert fired_wiring(wiring_config(), exclude: [:prod_guard, :slow]) == [:excludes]
    assert fired_wiring(wiring_config(), exclude: [:test]) == [:excludes]
    assert fired_wiring(wiring_config(), exclude: [:test], include: [location: {"x", 1}]) == []
  end

  test "excluding :git_diff while CI is set fails" do
    assert fired_wiring(wiring_config(), [exclude: [:git_diff]], true) == [:git_diff_excluded]
    assert fired_wiring(wiring_config(), [exclude: [:git_diff]], false) == []
  end

  test "floor exclusion is allowed only outside the selected floor lane" do
    for ci? <- [false, true] do
      assert fired_wiring(wiring_config(), [exclude: [:floor]], ci?, false) == []
      assert fired_wiring(wiring_config(), [exclude: [:floor]], ci?, true) == [:floor_excluded]
      assert fired_wiring(wiring_config(), [exclude: [:prod_guard, :release]], ci?, true) == []
    end
  end

  test "core exclusion is allowed only on the selected floor lane" do
    for ci? <- [false, true] do
      assert fired_wiring(wiring_config(), [exclude: [:core]], ci?, true) == []
      assert fired_wiring(wiring_config(), [exclude: [:core]], ci?, false) == [:core_excluded]
    end
  end

  test "lane exclusions do not permit unrelated test exclusions" do
    for ci? <- [false, true] do
      assert fired_wiring(wiring_config(), [exclude: [:core, :slow]], ci?, true) == [:excludes]
      assert fired_wiring(wiring_config(), [exclude: [:floor, :slow]], ci?, false) == [:excludes]

      assert fired_wiring(wiring_config(), [exclude: [:inets_trace_core_only]], ci?, true) == [
               :excludes
             ]
    end
  end

  for {label, rule, edit} <- @lint_controls, family <- [:base, :real] do
    @tag lint: {family, rule, edit}
    test "lint control (#{family}): #{label}", %{lint: {family, rule, edit}} do
      files = lint_files(family)
      original = files["ci.yml"]
      mutated = original |> lint_text(family) |> lint_edit(edit)

      assert rule == nil or mutated != original
      assert rule != nil or List.keymember?(jobs(mutated), "lint", 0)
      assert fired(Map.put(files, "ci.yml", mutated)) -- tolerated(family) == List.wrap(rule)
    end
  end

  for {label, lines, verdict} <- [
        {"exactly 250 lines passes", 250, []},
        {"251 lines fires ci_lines", 251, [:ci_lines]}
      ] do
    @tag boundary: {lines, verdict}
    test "lint control (base): #{label}", %{boundary: {lines, verdict}} do
      text = with_lint(File.read!(@base))
      padded = String.replace(text, "name: ci\n", "name: ci\n" <> pad(lines - newlines(text)))

      assert newlines(padded) == lines
      assert fired(Map.put(base_files(), "ci.yml", padded)) == verdict
    end
  end

  for {label, result, ok?} <- [
        {"success", "success", true},
        {"failure", "failure", false},
        {"skipped", "skipped", false},
        {"cancelled", "cancelled", false}
      ] do
    @tag gate: {result, ok?}
    test "lint control (gate): ci-gate #{label}", %{gate: {result, ok?}} do
      assert System.find_executable("jq") != nil, "ci-gate evaluation needs jq"

      needs = %{
        "core" => %{"result" => "success"},
        "lint" => %{"result" => result},
        "nightly" => %{"result" => "skipped"}
      }

      env = [{"NEEDS", JSON.encode!(needs)}, {"HEAD_REF", "test/feature-branch"}]
      script = Enum.join(@ci_gate_script, "\n")
      {_out, status} = System.cmd("bash", ["-c", script], env: env, stderr_to_stdout: true)

      assert status == 0 == ok?
    end
  end

  test "lint control (gate): the real ci-gate step is the pinned script" do
    {_, gate} = jobs(real_files()["ci.yml"]) |> List.keyfind("ci-gate", 0)

    assert step?(gate, &gate_step?/1)
  end

  defp workflow_violations(files) do
    workflows = Map.take(files, @workflows)

    Enum.flat_map(files, &text_violations/1) ++
      Enum.flat_map(workflows, &timeout_violations/1) ++
      ci_violations(files["ci.yml"]) ++
      gate_count_violations(workflows) ++
      check(newlines(files["ci.yml"]) <= 250, {:ci_lines, "ci.yml", newlines(files["ci.yml"])}) ++
      check(
        newlines(files["action.yml"]) <= 60,
        {:action_lines, "action.yml", newlines(files["action.yml"])}
      )
  end

  defp text_violations({file, text}) do
    numbered = text |> lines() |> Enum.with_index(1)

    Enum.flat_map(numbered, &line_violations(file, &1)) ++
      for(ref <- uses_refs(text), violation <- uses_violations(file, ref), do: violation) ++
      node_violations(file, text) ++
      for(
        [match] <- Regex.scan(~r/(?i)phase[-_. ]?\d+|verify\.phase/, text),
        do: {:phase_name, file, match}
      )
  end

  defp line_violations(file, {line, n}) do
    at = "#{file}:#{n}"

    check(not String.contains?(line, "\t"), {:tab, at, line}) ++
      check(not (line =~ ~r/(?:\A|:\s+|-\s+)[&*][A-Za-z_]/), {:anchor, at, line}) ++
      check(not String.contains?(line, "<<:"), {:merge_key, at, line}) ++
      check(String.length(line) <= 120, {:line_length, at, String.length(line)}) ++
      check(not (line =~ ~r/\A\s*(?:- )?paths(?:-ignore)?:/), {:paths_filter, at, line}) ++
      image_violations(at, line)
  end

  defp image_violations(at, line) do
    case Regex.run(~r/\A\s*(?:- )?(?:image|container):\s*(\S.*)\z/, line) do
      [_, ref] -> check(ref =~ ~r/@sha256:[0-9a-f]{64}\z/, {:unpinned_image, at, ref})
      nil -> []
    end
  end

  defp uses_refs(text) do
    for line <- lines(text), [_, value] <- [Regex.run(~r/\A\s*(?:- )?uses:(.*)\z/, line)] do
      case Regex.run(~r/\A\s*(\S+)(?:\s+#.*)?\z/, value) do
        [_, ref] -> ref
        nil -> String.trim(value)
      end
    end
  end

  defp uses_violations(file, "./.github/workflows/" <> _ = ref),
    do: check(ref == @allowed_reusable[file], {:reusable, file, ref})

  defp uses_violations(file, ref), do: check(pinned?(ref), {:unpinned_uses, file, ref})

  defp pinned?(ref) do
    ref == "./.github/actions/setup" or
      ref =~ ~r/\A[\w.-]+\/[\w.-]+(?:\/[\w.\/-]+)?@[0-9a-f]{40}\z/ or
      ref =~ ~r/\Adocker:\/\/\S+@sha256:[0-9a-f]{64}\z/
  end

  defp node_violations(file, text) do
    for {segment, body} <- segments(file, text),
        segment not in @node_jobs,
        Enum.any?(body, &(&1 =~ ~r/\b(?:setup-node|npm|npx|pnpm|yarn|node|bun|deno|corepack)\b/)),
        do: {:node, file, segment}
  end

  defp segments("action.yml", text), do: [{"action.yml", lines(text)}]

  defp segments(_file, text) do
    [{"(workflow)", text |> lines() |> Enum.take_while(&(&1 != "jobs:"))} | jobs(text)]
  end

  defp timeout_violations({file, text}) do
    for {id, body} <- jobs(text),
        key(body, "uses") == nil,
        violation <- timeout(file, id, key(body, "timeout-minutes")),
        do: violation
  end

  defp timeout(file, id, nil), do: [{:no_timeout, file, id}]
  defp timeout(file, id, value), do: check(value =~ ~r/\A\d+\z/, {:timeout_not_literal, file, id})

  defp gate_count_violations(workflows) do
    gates = for {file, text} <- workflows, {"ci-gate", _} <- jobs(text), do: file

    check(gates == ["ci.yml"], {:ci_gate_count, "ci-gate", gates})
  end

  defp ci_violations(text) do
    jobs = jobs(text)
    job = &(List.keyfind(jobs, &1, 0, {&1, []}) |> elem(1))

    check(not String.contains?(text, "workflow_call"), {:workflow_call, "ci.yml", nil}) ++
      for(
        {line, n} <- Enum.with_index(lines(text), 1),
        bypass?(line),
        do: {:bypass, "ci.yml:#{n}", line}
      ) ++
      check(step?(job.("core"), &core_ci_step?/1), {:core_mix_ci, "core", nil}) ++
      floor_violations(jobs) ++
      matrix_violations(jobs, "core", :core_partition_matrix, &core_ci_step?/1, @core_partitions) ++
      matrix_violations(jobs, "floor", :floor_partition_matrix, &floor_ci_step?/1, @floor_step) ++
      check(step?(job.("core"), &full_checkout?/1), {:core_fetch_depth, "core", nil}) ++
      check(
        "  EVENT_BEFORE: ${{ github.event.before }}" in workflow_env(text),
        {:event_before, "env", nil}
      ) ++
      check(
        step?(job.("ci-health"), &("run: mix test test/contract/ci_shape_test.exs" in &1)),
        {:ci_health_shape, "ci-health", nil}
      ) ++
      check(step?(job.("ci-health"), &regression_step?/1), {:ci_health_failure, "ci-health", nil}) ++
      check(step?(job.("nightly"), &regression_step?/1), {:nightly_failure, "nightly", nil}) ++
      gate_violations(jobs) ++
      lint_violations(jobs)
  end

  # Phase 21 adds the job; the real family keeps working whether or not it exists.
  defp with_lint(text) do
    if List.keymember?(jobs(text), "lint", 0) do
      text
    else
      {head, ["jobs:" | tail]} = text |> lines() |> Enum.split_while(&(&1 != "jobs:"))

      (head ++ ["jobs:" | lines(@lint_job)] ++ tail)
      |> Enum.join("\n")
      |> map_job("ci-gate", &rewrite_needs(&1, fn items -> ["lint" | items] end, :flow))
    end
  end

  defp lint_files(:base), do: base_files()
  defp lint_files(:real), do: real_files()

  defp lint_text(text, :base), do: with_lint(text)
  defp lint_text(text, :real), do: text |> with_lint() |> compact()

  # The real file's size is not this test's to control; the 250 line edge is pinned on the base.
  defp tolerated(:base), do: []
  defp tolerated(:real), do: [:ci_lines]

  defp compact(text), do: (text |> lines() |> Enum.reject(&(&1 == "")) |> Enum.join("\n")) <> "\n"

  defp pad(count), do: String.duplicate("#\n", count)

  defp map_job(text, id, fun) do
    header = "  #{id}:"
    {before, [^header | rest]} = text |> lines() |> Enum.split_while(&(&1 != header))
    {body, tail} = Enum.split_while(rest, &(not (&1 =~ ~r/\A  [\w-]+:\s*\z|\A[^\s#]/)))
    Enum.join(before ++ fun.([header | body]) ++ tail, "\n")
  end

  defp rewrite_needs(lines, fun, style) do
    Enum.flat_map(lines, fn
      "    needs: [" <> list ->
        list
        |> String.trim_trailing("]")
        |> String.split(",")
        |> Enum.map(&String.trim/1)
        |> fun.()
        |> needs_lines(style)

      line ->
        [line]
    end)
  end

  defp needs_lines(items, :flow), do: ["    needs: [#{Enum.join(items, ", ")}]"]
  defp needs_lines(items, :block), do: ["    needs:" | Enum.map(items, &"      - #{&1}")]

  defp drop_gate_lint(text, style) do
    map_job(text, "ci-gate", fn lines ->
      rewrite_needs(lines, fn items -> List.delete(items, "lint") end, style)
    end)
  end

  defp lint_edit(text, :none), do: text

  defp lint_edit(text, :needs_block),
    do: map_job(text, "ci-gate", &rewrite_needs(&1, fn items -> items end, :block))

  defp lint_edit(text, :needs_last),
    do:
      map_job(
        text,
        "ci-gate",
        &rewrite_needs(&1, fn i -> List.delete(i, "lint") ++ ["lint"] end, :flow)
      )

  defp lint_edit(text, :drop_needs_flow), do: drop_gate_lint(text, :flow)

  defp lint_edit(text, :drop_needs_block), do: drop_gate_lint(text, :block)

  defp lint_edit(text, :drop_job), do: map_job(text, "lint", fn _ -> [] end)

  defp lint_edit(text, :no_timeout),
    do: map_job(text, "lint", &Enum.reject(&1, fn l -> l =~ ~r/\A    timeout-minutes:/ end))

  defp lint_edit(text, :timeout_expression) do
    map_job(text, "lint", fn lines ->
      Enum.map(
        lines,
        &Regex.replace(~r/\A    timeout-minutes:.*/, &1, "    timeout-minutes: ${{ inputs.t }}")
      )
    end)
  end

  defp lint_edit(text, :unpin),
    do:
      map_job(text, "lint", &Enum.map(&1, fn l -> Regex.replace(~r/@[0-9a-f]{40}/, l, "@v7") end))

  defp lint_edit(text, {:add_key, line}),
    do: map_job(text, "lint", fn [h | rest] -> [h, line | rest] end)

  defp lint_edit(text, {:drop_command, fragment}),
    do: map_job(text, "lint", &Enum.reject(&1, fn l -> String.contains?(l, fragment) end))

  defp lint_edit(text, :tolerate_skipped_lint) do
    String.replace(
      text,
      ~s|(.key == "nightly" and|,
      ~s|((.key == "nightly" or .key == "lint")\n            and|,
      global: false
    )
  end

  # A command run through `bash -c` or an `env` wrapper is not recognized.
  defp lint_violations(jobs) do
    case List.keyfind(jobs, "lint", 0) do
      nil ->
        []

      {_, body} ->
        check(key(body, "if") == nil, {:lint_if, "lint", key(body, "if")}) ++
          check(key(body, "needs") == nil, {:lint_needs, "lint", key(body, "needs")}) ++
          for(
            {name, tail} <- @lint_commands,
            not lint_command?(body, Regex.compile!(@lint_prefix <> tail)),
            do: {:lint_command, "lint", name}
          )
    end
  end

  defp lint_command?(body, regex) do
    body
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&String.starts_with?(&1, "#"))
    |> Enum.flat_map(&String.split(&1, ~r/&&|;/))
    |> Enum.any?(&Regex.match?(regex, String.trim(&1)))
  end

  defp gate_violations(jobs) do
    case List.keyfind(jobs, "ci-gate", 0) do
      nil ->
        []

      {_, body} ->
        gate_body_violations(
          body,
          for({id, _} <- jobs, id != "ci-gate", id not in @schedule_only, do: id)
        )
    end
  end

  defp gate_body_violations(body, expected_needs) do
    check(key(body, "if") == "always()", {:ci_gate_always, "ci-gate", key(body, "if")}) ++
      check(key(body, "strategy") == nil, {:ci_gate_strategy, "ci-gate", nil}) ++
      check(
        MapSet.new(needs(body)) == MapSet.new(expected_needs),
        {:ci_gate_needs, "ci-gate", needs(body)}
      ) ++
      check(step?(body, &gate_step?/1), {:ci_gate_step, "ci-gate", nil})
  end

  defp gate_step?(step) do
    {env, script} =
      step
      |> Enum.reject(&(&1 == ""))
      |> Enum.split_while(&(&1 != "run: |"))

    env = Enum.reject(env, &String.starts_with?(&1, "#"))
    Enum.sort(env) == Enum.sort(@ci_gate_env) and gate_script?(script)
  end

  defp gate_script?(["run: |" | script]),
    do: Enum.drop_while(script, &String.starts_with?(&1, "#")) == @ci_gate_script

  defp gate_script?(_), do: false

  defp core_ci_step?(step),
    do: "run: mix ci" in step or Enum.any?(step, &Regex.match?(@core_partitions, &1))

  defp floor_ci_step?(step), do: Enum.any?(step, &Regex.match?(@floor_step, &1))

  defp floor_violations(jobs) do
    case List.keyfind(jobs, "floor", 0) do
      nil -> []
      {_, body} -> check(step?(body, &floor_ci_step?/1), {:floor_test_step, "floor", nil})
    end
  end

  defp matrix_violations(jobs, id, rule, accepted?, regex) do
    case List.keyfind(jobs, id, 0) do
      nil ->
        []

      {_, body} ->
        matching = body |> steps() |> Enum.filter(accepted?)

        count =
          Enum.find_value(matching, fn step -> Enum.find_value(step, &leg_count(regex, &1)) end)

        job = %{id: id, body: body, lines: Enum.map(body, &String.trim/1), matching: matching}

        for problem <- matrix_problems(job, count), do: {rule, id, problem}
    end
  end

  defp leg_count(regex, line) do
    case Regex.run(regex, line) do
      [_, count] -> String.to_integer(count)
      _ -> nil
    end
  end

  defp matrix_problems(job, count) do
    partition_lines = Enum.filter(job.lines, &(&1 =~ ~r/\A(?:- )?partition:/))

    check(length(job.matching) <= 1, :duplicate_test_step) ++
      if count do
        leg_problems(job, partition_lines, count)
      else
        check(partition_lines == [], :stray_partition)
      end
  end

  defp leg_problems(job, partition_lines, count) do
    env_lines = Enum.filter(job.lines, &String.starts_with?(&1, "MIX_TEST_PARTITION:"))
    name = key(job.body, "name")

    check(key(job.body, "strategy") != nil, :no_strategy) ++
      check("matrix:" in job.lines, :no_matrix) ++
      check(partition_lines == ["partition: [#{Enum.join(1..count, ", ")}]"], :partition_list) ++
      check(env_lines == [@partition_env], :partition_env) ++
      check(not Enum.any?(job.lines, &(&1 =~ ~r/\A(?:- )?(?:exclude|include):/)), :matrix_filter) ++
      check(key(job.body, "if") == nil, :job_if) ++
      check(
        not Enum.any?(job.matching, &Enum.any?(&1, fn l -> String.starts_with?(l, "if:") end)),
        :step_if
      ) ++
      check(name == nil or String.starts_with?(name, job.id), :leg_name)
  end

  defp full_checkout?(step) do
    Enum.any?(step, &String.starts_with?(&1, "uses: actions/checkout@")) and
      "fetch-depth: 0" in step
  end

  defp regression_step?(step) do
    Enum.any?(step, &(&1 =~ ~r/\Aif: failure\(\)(?:\s|\z)/)) and
      Enum.any?(step, &String.starts_with?(&1, "run: bin/ci_health --file-regression "))
  end

  defp bypass?(line) do
    line =~
      ~r/continue-on-error|\|\|\s*(?:true|:)(?=\s|;|\z)|\bset \+[a-zA-Z]*e|\bif:\s*(?:false|\$\{\{\s*false\s*\}\})\s*\z/
  end

  defp workflow_env(text) do
    text
    |> lines()
    |> Enum.drop_while(&(&1 != "env:"))
    |> Enum.drop(1)
    |> Enum.take_while(&String.starts_with?(&1, "  "))
  end

  defp jobs(text) do
    text
    |> lines()
    |> Enum.drop_while(&(&1 != "jobs:"))
    |> Enum.drop(1)
    |> Enum.take_while(&(not (&1 =~ ~r/\A[^\s#]/)))
    |> Enum.reduce([], &add_job_line/2)
    |> Enum.map(fn {id, body} -> {id, Enum.reverse(body)} end)
    |> Enum.reverse()
  end

  defp add_job_line(line, acc) do
    case {Regex.run(~r/\A  ([\w-]+):\s*\z/, line), acc} do
      {[_, id], _} -> [{id, []} | acc]
      {nil, [{id, body} | rest]} -> [{id, [line | body]} | rest]
      {nil, []} -> []
    end
  end

  defp key(body, name) do
    prefix = "    #{name}:"

    Enum.find_value(
      body,
      &(String.starts_with?(&1, prefix) && String.trim(String.replace_prefix(&1, prefix, "")))
    )
  end

  defp needs(body) do
    case key(body, "needs") do
      nil ->
        []

      "" ->
        body |> Enum.drop_while(&(&1 != "    needs:")) |> Enum.drop(1) |> block_items()

      "[" <> list ->
        list
        |> String.trim_trailing("]")
        |> String.split(",", trim: true)
        |> Enum.map(&String.trim/1)

      one ->
        [one]
    end
  end

  defp block_items(lines) do
    for "      - " <> item <- Enum.take_while(lines, &String.starts_with?(&1, "      - ")),
        do: String.trim(item)
  end

  defp step?(body, predicate), do: Enum.any?(steps(body), predicate)

  defp steps(body) do
    body
    |> Enum.drop_while(&(&1 != "    steps:"))
    |> Enum.drop(1)
    |> Enum.take_while(&(&1 == "" or String.starts_with?(&1, "      ")))
    |> Enum.reduce([], &add_step_line/2)
    |> Enum.map(&Enum.reverse/1)
  end

  defp add_step_line("      - " <> first, acc), do: [[String.trim(first)] | acc]
  defp add_step_line(line, [step | rest]), do: [[String.trim(line) | step] | rest]
  defp add_step_line(_line, []), do: []

  defp inventory_violations(paths) do
    check(
      Enum.sort(paths) == Enum.sort(@github_files),
      {:github_files, ".github", paths -- @github_files}
    )
  end

  defp wiring_violations(config, exunit, ci?, floor?) do
    aliases = Keyword.get(config, :aliases, [])
    filters = Keyword.get(config, :test_ignore_filters, [])
    excludes = Enum.map(Keyword.get(exunit, :exclude, []), &tag_name/1)
    include? = Keyword.get(exunit, :include, []) != []

    check(@ci_test_step in List.wrap(aliases[:ci]), {:ci_alias, "mix.exs", aliases[:ci]}) ++
      for(
        {name, steps} <- aliases,
        text <- alias_texts(name, steps),
        phase?(text),
        do: {:phase_name, "mix.exs", text}
      ) ++
      check(
        ignored?(filters, "test/fixtures/x.ex"),
        {:ignore_filters, "mix.exs", "test/fixtures/x.ex"}
      ) ++
      check(
        ignored?(filters, "test/support/git_diff.ex"),
        {:ignore_filters, "mix.exs", "test/support/git_diff.ex"}
      ) ++
      for(
        path <- ~w(test/contract/x_test.exs test/planning/x_test.exs),
        ignored?(filters, path),
        do: {:ignore_filters, "mix.exs", path}
      ) ++
      for(
        key <- [:test_paths, :test_pattern, :test_load_filters],
        Keyword.has_key?(config, key),
        do: {:test_path_override, "mix.exs", key}
      ) ++
      for(
        tag <- excludes,
        tag not in @allowed_excludes,
        not (tag == :test and include?),
        do: {:excludes, "test_helper.exs", tag}
      ) ++
      check(
        not (ci? and :git_diff in excludes),
        {:git_diff_excluded, "test_helper.exs", :git_diff}
      ) ++
      check(
        not (floor? and :floor in excludes),
        {:floor_excluded, "test_helper.exs", :floor}
      ) ++
      check(
        not (not floor? and :core in excludes),
        {:core_excluded, "test_helper.exs", :core}
      )
  end

  defp alias_texts(name, steps),
    do: [to_string(name) | Enum.filter(List.wrap(steps), &is_binary/1)]

  defp tag_name({tag, _value}), do: tag
  defp tag_name(tag), do: tag

  defp ignored?(filters, path), do: Enum.any?(filters, &filter_matches?(&1, path))

  defp filter_matches?(%Regex{} = regex, path), do: Regex.match?(regex, path)
  defp filter_matches?(file, path) when is_binary(file), do: file == path
  defp filter_matches?(fun, path) when is_function(fun, 1), do: fun.(path)

  defp phase?(text), do: text =~ ~r/(?i)phase[-_. ]?\d+|verify\.phase/

  defp control_files("core", opts), do: ci_files(opts)
  defp control_files("floor", opts), do: ci_files([], opts)

  defp ci_files(core, floor \\ nil) do
    text =
      Regex.replace(~r/  core:\n.*?\n\n(?=  nightly:)/s, File.read!(@base), fn _ ->
        job_text("core", core) <> "\n"
      end)

    Map.put(base_files(), "ci.yml", add_floor(text, floor))
  end

  defp add_floor(text, nil), do: text

  defp add_floor(text, opts) do
    text
    |> String.replace("  nightly:\n", job_text("floor", opts) <> "\n  nightly:\n", global: false)
    |> String.replace(@gate_needs, "    needs: [core, floor, nightly]\n", global: false)
  end

  defp job_text(id, opts) do
    count = opts[:partitions]
    command = Keyword.get(opts, :command) || base_command(id, count)

    (job_header(id, opts) ++ job_env(id, opts) ++ job_steps(command, opts))
    |> Enum.filter(& &1)
    |> Enum.join("\n")
    |> Kernel.<>("\n")
  end

  defp job_header(id, opts) do
    count = opts[:partitions]
    matrix = Keyword.get(opts, :matrix, count && ["partition: [#{Enum.join(1..count, ", ")}]"])
    name = if opts[:name] == :leg, do: "#{id} (${{ matrix.partition }})", else: opts[:name]

    ["  #{id}:", name && "    name: #{name}", "    runs-on: ubuntu-24.04"] ++
      ["    timeout-minutes: 15"] ++ indent(opts[:job_extra], 4) ++ strategy(matrix || [])
  end

  defp job_env(id, opts) do
    partition_env = Keyword.get(opts, :partition_env, opts[:partitions] && @partition_env)
    floor_env = if id == "floor", do: ["      FABLEBOOK_FLOOR: '1'"], else: []

    ["    env:", "      MIX_ENV: test"] ++
      floor_env ++
      indent(if(partition_env, do: [partition_env], else: []), 6) ++
      indent(opts[:env_extra], 6)
  end

  defp job_steps(command, opts) do
    gated = ["      - if: matrix.partition == 1\n        run: bin/verify_operator_host"]
    duplicate = [step_text(command, opts[:duplicate_if])]

    [
      "    steps:",
      "      - uses: actions/checkout@#{@sha} # v7.0.1",
      "        with:",
      "          fetch-depth: 0",
      "          persist-credentials: false",
      "      - uses: ./.github/actions/setup"
    ] ++
      if(opts[:gated], do: gated, else: []) ++
      [step_text(command, opts[:step_if])] ++ if(opts[:duplicate], do: duplicate, else: [])
  end

  defp base_command("core", count), do: "mix ci" <> partition_flag(count)

  defp base_command("floor", count),
    do: "mix test --warnings-as-errors --include prod_guard" <> partition_flag(count)

  defp partition_flag(nil), do: ""
  defp partition_flag(count), do: " --partitions #{count}"

  defp step_text(command, nil), do: "      - run: #{command}"
  defp step_text(command, condition), do: "      - if: #{condition}\n        run: #{command}"

  defp strategy([]), do: []

  defp strategy(matrix),
    do: ["    strategy:", "      fail-fast: false", "      matrix:"] ++ indent(matrix, 8)

  defp indent(lines, width), do: Enum.map(lines || [], &(String.duplicate(" ", width) <> &1))

  defp check(true, _violation), do: []
  defp check(false, violation), do: [violation]

  defp lines(text), do: String.split(text, "\n")

  defp newlines(text), do: length(:binary.matches(text, "\n"))

  defp fired(files), do: files |> workflow_violations() |> Enum.map(&elem(&1, 0)) |> Enum.uniq()

  defp fired_wiring(
         config,
         exunit \\ [exclude: [:prod_guard, :release]],
         ci? \\ false,
         floor? \\ false
       ) do
    config |> wiring_violations(exunit, ci?, floor?) |> Enum.map(&elem(&1, 0)) |> Enum.uniq()
  end

  defp wiring_config do
    [
      aliases: [ci: ["format --check-formatted", @ci_test_step]],
      test_ignore_filters: [
        &String.starts_with?(&1, "test/fixtures/"),
        &String.starts_with?(&1, "test/support/")
      ]
    ]
  end

  defp put_alias(config, name, steps),
    do: Keyword.update!(config, :aliases, &Keyword.put(&1, name, steps))

  defp ci?, do: System.get_env("CI") not in [nil, ""]

  defp real_files do
    workflows = Map.new(@workflows, &{&1, File.read!(".github/workflows/" <> &1)})
    Map.put(workflows, "action.yml", File.read!(".github/actions/setup/action.yml"))
  end

  defp base_files, do: Map.put(real_files(), "ci.yml", File.read!(@base))
end
