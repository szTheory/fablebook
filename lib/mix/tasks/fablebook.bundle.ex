# A dependency compiles under Mix.env() == :prod whatever the host's environment, so the
# host's environment is read from its per-environment build directory as well.
if Mix.env() in [:dev, :test] or Path.basename(Mix.Project.build_path()) in ["dev", "test"] do
  defmodule Mix.Tasks.Fablebook.Bundle do
    @moduledoc """
    Writes a redacted bundle for one compiled Scenario.

        mix fablebook.bundle book/story/scenario [--out DIR]

    The selector is three or more `/`-separated segments compared exactly against
    the compiled catalog: the first is the Book id, the last is the Scenario id,
    and the segments between them, rejoined with `/`, are the Story id.

    The command writes `BUNDLE.md` and `bundle.json` (schema `fablebook.bundle/1`)
    into `--out`. Without `--out` the destination is
    `_build/fablebook/bundles/<book-id>/<story-id>/<scenario-id>` under the current
    directory, so Scenarios that share an id in different Stories never collide. A Book
    whose bundle module defines `c:Fablebook.Bundle.root/0` sets the approved
    root instead, and the destination must be a strict descendant of it. An
    identical existing destination is a successful no-op; a different one,
    a symlink escape, a repeated `--out` or a blank value is refused and nothing
    is written. A root that is not an absolute path, or is `/`, is refused.
    These checks assume no other process rewrites the output tree while the
    command runs.

    Both files are labelled `no-browser`: they carry the rendered markup and the
    Contract, never a browser capture. Private paths, environment values, secrets
    and tokens are redacted before anything is written, and a final scan of both
    files refuses the whole bundle when anything slipped through.

    The command runs only in development and test. It renders the Scenario
    without starting the host application, so a host whose components need a
    running endpoint gets a typed `:render_failed` error instead of a bundle.
    Every failure, including a rejected selector, is a `Mix.Error`. Markup outside
    the allowlist is refused with the tag name, never its attributes or text.
    """

    use Mix.Task

    alias Fablebook.Bundle.{Builder, Publish, Redact, Selector}
    alias Fablebook.{Catalog, Error}

    @shortdoc "Writes a redacted bundle for one compiled Scenario"
    @requirements ["app.config"]
    @default_out "_build/fablebook/bundles"

    @impl Mix.Task
    def run(args) do
      ensure_env!()
      {selector, out} = parse!(args)
      cwd = File.cwd!()
      resolved = resolve!(selector)
      %{module: module, redact: hook} = resolved.book.bundle
      root = approved_root!(module, cwd)
      destination = destination!(out, resolved.ids, root, cwd)

      ctx =
        Redact.new(
          env: System.get_env(),
          cwd: cwd,
          build_path: Mix.Project.build_path(),
          hook: hook
        )

      opts = [redact: ctx, project_root: project_root(cwd, root), enrich: enrich(module)]

      resolved
      |> Map.take([:ids, :entry])
      |> Builder.build(opts)
      |> publish(destination, %{
        root: root,
        cwd: cwd,
        verify: &Redact.verify_artifact(ctx, &1, &2)
      })
      |> done!(ctx)
    end

    defp ensure_env! do
      if Mix.env() not in [:dev, :test], do: fail!("Bundle generation is development/test only")
    end

    defp parse!(args) do
      {opts, positional, invalid} = OptionParser.parse(args, strict: [out: [:string, :keep]])

      with [] <- invalid,
           [selector] <- positional,
           {:ok, out} <- out(Keyword.get_values(opts, :out)) do
        {selector, out}
      else
        _ -> fail!("Expected one Scenario selector and at most one nonblank --out destination")
      end
    end

    defp out([]), do: {:ok, nil}

    defp out([value]) do
      if String.trim(value) == "", do: :error, else: {:ok, value}
    end

    defp out(_several), do: :error

    defp resolve!(selector) do
      with {:ok, modules} <- Catalog.compiled_modules(Mix.Project.config()[:app]),
           {:ok, triple} <- Selector.parse(selector),
           {:ok, resolved} <- Selector.resolve(modules, triple) do
        resolved
      else
        {:error, %Error{message: message}} -> fail!(message)
        _ -> fail!("Could not enumerate the compiled host modules")
      end
    end

    defp destination!(out, %{"book" => book, "story" => story, "scenario" => scenario}, root, cwd) do
      out = out || Path.join([@default_out, book, story, scenario])

      case Publish.resolve(out, %{root: root, cwd: cwd}) do
        {:ok, destination} -> destination
        {:error, %Error{message: message}} -> fail!(message)
      end
    end

    @doc false
    def project_root(cwd, root) do
      shared = Publish.chain_start(cwd, root)
      home = System.user_home() |> to_string() |> Path.expand()

      if shared == "/" or home == shared or String.starts_with?(home, shared <> "/"),
        do: cwd,
        else: shared
    end

    defp approved_root!(module, cwd) do
      root = if exports?(module, :root, 0), do: module.root(), else: cwd

      if is_binary(root) and Path.type(root) == :absolute and Path.expand(root) != "/",
        do: Path.expand(root),
        else: fail!("Book root is invalid")
    end

    defp enrich(module) do
      if exports?(module, :enrich, 1), do: &module.enrich/1
    end

    defp exports?(nil, _function, _arity), do: false

    defp exports?(module, function, arity) do
      match?({:module, ^module}, Code.ensure_loaded(module)) and
        function_exported?(module, function, arity)
    end

    defp publish({:ok, built}, destination, options),
      do: Publish.write(destination, Map.take(built, [:markdown, :json]), options)

    defp publish({:error, %Error{}} = error, _destination, _options), do: error

    defp done!(:ok, _ctx), do: Mix.shell().info("Bundle written")

    defp done!({:error, %Error{} = error}, ctx),
      do: ctx |> Redact.error(error) |> failure_message() |> fail!()

    @doc false
    def failure_message(%Error{message: message, details: details}),
      do: message <> rejected_tag(details)

    defp rejected_tag(%{reason: :tag_not_allowed, tag: tag}) when is_binary(tag) do
      if Regex.match?(~r/\A[a-z][a-z0-9-]*\z/, tag), do: " (tag: #{tag})", else: ""
    end

    defp rejected_tag(_details), do: ""

    @spec fail!(String.t()) :: no_return()
    defp fail!(message), do: Mix.raise("bundle generation failed: " <> message)
  end
end
