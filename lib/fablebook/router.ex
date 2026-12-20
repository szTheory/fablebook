defmodule Fablebook.Router do
  @literal_book_error "Book must be a literal module alias or module reference"

  @moduledoc """
  Mounts Fablebook in a Phoenix router.

  Mount it inside the `dev_routes` block that `phx.new` generates, so it is
  never reachable in a prod build:

      if Application.compile_env(:my_app, :dev_routes) do
        import Fablebook.Router

        scope "/dev" do
          pipe_through :browser

          fablebook "/fablebook", MyAppWeb.Storybook
        end
      end

  A mount that a prod build can reach fails to compile.

  Besides the catalog route, `fablebook/3` emits the Canvas routes under
  `<path>/canvas`. A Scenario Canvas is served at
  `<path>/canvas/:book_id/:story_id/:scenario_id`, while `<path>/canvas` and
  `<path>/canvas/*rest` show the unavailable panel instead of a 404. The Canvas
  lives in the enclosing scope, so it runs the same pipeline and root layout as
  the workbench, and its LiveView session uses `layout: false`.
  """

  @canvas_options_schema [
    canvas_pipeline: [type: :atom],
    canvas_root_layout: [type: {:or, [{:tuple, [:atom, :atom]}, {:in, [false]}]}],
    csp_nonce_assign_key: [type: :atom, default: :csp_nonce]
  ]

  @doc """
  Mounts the compiled catalog LiveView for `book` at `path` and its Canvas routes.

  ## Options

    * `:canvas_pipeline` - an atom naming one extra pipeline that only the Canvas
      routes pipe through, after the enclosing pipelines. It adds a pipeline;
      naming a pipeline the enclosing scope already uses is a compile error.
      Defaults to no extra pipeline.

    * `:canvas_root_layout` - `{module, template}` or `false`, set as the
      `root_layout` of the Canvas LiveView session. Defaults to the root layout
      that the enclosing pipeline puts.

    * `:csp_nonce_assign_key` - the `conn.assigns` key that holds the host's
      CSP nonce, carried to the workbench and Canvas through the LiveView
      session. Defaults to `:csp_nonce`.

  Options are read from the router source without evaluating it, so each must be
  a literal atom, module alias or `false`.
  """
  defmacro fablebook(path, book, opts \\ []) do
    if Mix.env() == :prod do
      description = prod_description(path, book, Mix.Project.config()[:app])

      quote do
        raise CompileError,
          file: unquote(__CALLER__.file),
          line: unquote(__CALLER__.line),
          description: unquote(description)
      end
    else
      book = resolve_book(book, __CALLER__)
      canvas_opts = resolve_canvas_options(opts, __CALLER__)
      nonce_key = Keyword.fetch!(canvas_opts, :csp_nonce_assign_key)
      canvas_session = canvas_session(path, book, canvas_opts)

      quote do
        require Phoenix.Router
        require Phoenix.LiveView.Router

        # credo:disable-for-next-line Credo.Check.Design.AliasUsage
        Phoenix.Router.get(unquote(path) <> "/assets/css-:digest", Fablebook.Assets, :css,
          as: :fablebook_asset_css
        )

        # credo:disable-for-next-line Credo.Check.Design.AliasUsage
        Phoenix.Router.get(unquote(path) <> "/assets/js-:digest", Fablebook.Assets, :js,
          as: :fablebook_asset_js
        )

        # Preserve the fully qualified call required by the router macro AST.
        # credo:disable-for-next-line Credo.Check.Design.AliasUsage
        Phoenix.LiveView.Router.live_session :fablebook_catalog,
          session:
            {Fablebook.Router, :__session__,
             [
               unquote(book),
               Phoenix.Router.scoped_path(__MODULE__, unquote(path)) <> "/assets",
               unquote(nonce_key)
             ]} do
          # Preserve the fully qualified call required by the router macro AST.
          # credo:disable-for-next-line Credo.Check.Design.AliasUsage
          Phoenix.LiveView.Router.live(
            unquote(path),
            Fablebook.BookLive,
            :catalog,
            as: :fablebook
          )
        end

        unquote(canvas_session)
      end
    end
  end

  @doc false
  @spec __session__(Plug.Conn.t(), module(), String.t(), atom()) :: map()
  def __session__(conn, book, asset_base, nonce_key) do
    %{
      "book" => book,
      "asset_base" => asset_base,
      "csp_nonce_assign_key" => nonce_key,
      "csp_nonce" => conn.assigns[nonce_key]
    }
  end

  defp canvas_session(path, book, canvas_opts) do
    nonce_key = Keyword.fetch!(canvas_opts, :csp_nonce_assign_key)

    session_opts =
      [
        session:
          quote(
            do:
              {Fablebook.Router, :__session__,
               [
                 unquote(book),
                 Phoenix.Router.scoped_path(__MODULE__, unquote(path)) <> "/assets",
                 unquote(nonce_key)
               ]}
          ),
        layout: false
      ] ++ Keyword.take(canvas_opts, [:root_layout])

    routes =
      quote do
        # Preserve the fully qualified call required by the router macro AST.
        # credo:disable-for-next-line Credo.Check.Design.AliasUsage
        Phoenix.LiveView.Router.live_session :fablebook_canvas, unquote(session_opts) do
          # credo:disable-for-next-line Credo.Check.Design.AliasUsage
          Phoenix.LiveView.Router.live(
            unquote(path) <> "/canvas",
            Fablebook.BookLive,
            :unavailable,
            as: :fablebook_canvas_unavailable
          )

          # credo:disable-for-next-line Credo.Check.Design.AliasUsage
          Phoenix.LiveView.Router.live(
            unquote(path) <> "/canvas/:book_id/:story_id/:scenario_id",
            Fablebook.BookLive,
            :canvas,
            as: :fablebook_canvas
          )

          # credo:disable-for-next-line Credo.Check.Design.AliasUsage
          Phoenix.LiveView.Router.live(
            unquote(path) <> "/canvas/*rest",
            Fablebook.BookLive,
            :unavailable,
            as: :fablebook_canvas_fallback
          )
        end
      end

    case Keyword.fetch(canvas_opts, :pipeline) do
      {:ok, pipeline} ->
        quote do
          # credo:disable-for-next-line Credo.Check.Design.AliasUsage
          Phoenix.Router.scope "/" do
            # credo:disable-for-next-line Credo.Check.Design.AliasUsage
            Phoenix.Router.pipe_through(unquote(pipeline))
            unquote(routes)
          end
        end

      :error ->
        routes
    end
  end

  defp resolve_canvas_options(opts_ast, caller) do
    unless Keyword.keyword?(opts_ast) do
      raise_option_error(caller, "options must be a literal keyword list")
    end

    literals =
      Enum.map(opts_ast, fn {key, value} -> {key, literal_option(key, value, caller)} end)

    validated =
      try do
        NimbleOptions.validate!(literals, @canvas_options_schema)
      rescue
        error in NimbleOptions.ValidationError -> raise_option_error(caller, error.message)
      end

    Enum.flat_map(validated, fn
      {:canvas_pipeline, pipeline} -> [pipeline: pipeline]
      {:canvas_root_layout, layout} -> [root_layout: layout]
      {:csp_nonce_assign_key, key} -> [csp_nonce_assign_key: key]
    end)
  end

  defp literal_option(:canvas_pipeline, pipeline, _caller)
       when is_atom(pipeline) and pipeline not in [nil, true, false],
       do: pipeline

  defp literal_option(:canvas_pipeline, _pipeline, caller),
    do: raise_option_error(caller, "canvas_pipeline must be a literal pipeline atom")

  defp literal_option(:canvas_root_layout, false, _caller), do: false

  defp literal_option(:canvas_root_layout, {module_ast, template}, caller)
       when is_atom(template) and template not in [nil, true, false] do
    if literal_book_ast?(module_ast) do
      resolved = Macro.expand(module_ast, %{caller | function: {:fablebook, 3}})

      if module_reference?(resolved) do
        {resolved, template}
      else
        raise_layout_error(caller)
      end
    else
      raise_layout_error(caller)
    end
  end

  defp literal_option(:canvas_root_layout, _layout, caller), do: raise_layout_error(caller)

  defp literal_option(:csp_nonce_assign_key, key, _caller)
       when is_atom(key) and key not in [nil, true, false],
       do: key

  defp literal_option(:csp_nonce_assign_key, _key, caller),
    do:
      raise_option_error(
        caller,
        "csp_nonce_assign_key must be a literal assign key atom"
      )

  defp literal_option(_unknown, _value, _caller), do: nil

  @spec raise_layout_error(Macro.Env.t()) :: no_return()
  defp raise_layout_error(caller),
    do:
      raise_option_error(
        caller,
        "canvas_root_layout must be false or a literal {module, template} tuple"
      )

  @spec raise_option_error(Macro.Env.t(), String.t()) :: no_return()
  defp raise_option_error(caller, description) do
    raise CompileError,
      file: caller.file,
      line: caller.line,
      description: description
  end

  defp prod_description(path, book, app) do
    mount = "fablebook #{Macro.to_string(path)}, #{Macro.to_string(book)}"

    """
    Fablebook cannot be mounted in a prod build

        #{mount}

    This mount is reachable when MIX_ENV=prod; move it inside the dev_routes block:

        if Application.compile_env(#{inspect(app)}, :dev_routes) do
          scope "/dev" do
            pipe_through :browser

            #{mount}
          end
        end
    """
  end

  defp resolve_book(book_ast, caller) do
    if literal_book_ast?(book_ast) do
      resolved = Macro.expand(book_ast, %{caller | function: {:fablebook, 2}})

      if module_reference?(resolved) do
        resolved
      else
        raise_book_error(caller)
      end
    else
      raise_book_error(caller)
    end
  end

  defp literal_book_ast?({:__aliases__, _, segments}) when is_list(segments) do
    segments != [] and Enum.all?(segments, &(is_atom(&1) and &1 not in [nil, true, false]))
  end

  defp literal_book_ast?(book), do: module_reference?(book)

  defp module_reference?(module) when is_atom(module) and module not in [nil, true, false] do
    module == Elixir or String.starts_with?(Atom.to_string(module), "Elixir.")
  end

  defp module_reference?(_other), do: false

  defp raise_book_error(caller) do
    raise CompileError,
      file: caller.file,
      line: caller.line,
      description: @literal_book_error
  end
end
