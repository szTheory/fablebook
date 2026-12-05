defmodule Fablebook.Bundle do
  @moduledoc """
  Behaviour a host implements to add its own evidence to a Scenario bundle.

  A bundle is the `BUNDLE.md` and `bundle.json` pair the `fablebook.bundle` Mix
  task writes for one Scenario: its rendered markup, its Contract, its
  citations and its checks. The generic pipeline needs nothing from the host.
  This behaviour is for the cases where a host knows more than the catalog does,
  such as pinned source evidence behind a Scenario.

  ## Connecting a host

  A Book names its bundle module and redaction hook with the optional `bundle`
  key of its declaration:

      bundle: [module: MyApp.BundleHost, redact: {MyApp.Redaction, :redact}]

  Both keys are optional. The shape is checked when the catalog is built;
  the module and the hook are looked up only when a bundle is written.

  ## Callbacks

  Both callbacks are optional.

    * `enrich/1` receives the Scenario's `t:context/0` after it has been
      rendered, sanitized and redacted, and returns a closed `t:enrichment/0` map
      or a `Fablebook.Error`. It runs before the generic redaction pass, so a
      host can refuse a Scenario outright. Keys outside the closed set, a
      provider-only field that reuses a generic field name, rows that are not
      string-keyed, and a `checks` entry that claims a Browser run are all
      rejected with an `:invalid_scenario` error.
    * `root/0` returns the approved output root. The output directory must be a
      strict descendant of it; the root itself is refused. Without it the working
      directory at task start is the root.

  ## The enrichment map

  Every key is optional. `:task`, `:situation` and `:citations` replace the generic
  defaults. `:checks` is merged over the defaults, which are all `"not-run"`. `:fields`
  adds provider-only top-level keys to `bundle.json`. `:markdown` replaces pieces of
  `BUNDLE.md`: `:task`, `:situation_note` and `:checks` replace the body of their
  section, and `:evidence` replaces the whole citations section, heading included.
  An override of `:checks` also replaces the line stating the `no-browser` capture;
  `bundle.json` always carries `"capture": "no-browser"`.

  ## The redact hook

  The hook is a function of two arguments:

      (String.t(), %{kind: :text | :attr | :citation | :contract | :detail, key: term()}) ->
        String.t() | {:ok, String.t()}

  `kind` and `key` say where the string came from and are read-only. Markup text
  and attribute values reach the hook as decoded text, so `O'Brien` arrives as
  written rather than as `O&#39;Brien`, and the replacement is escaped again before
  it is written. `:detail` is the error carrier: the message and every detail
  string of a failure pass through the hook before the task prints them, and when
  the hook fails there the message is withheld. The built-in rules
  always run first and cannot be disabled. The hook sees their `[redacted:<rule>]`
  markers, and its output is checked by the built-in rules again. A hook that
  raises, exits, hangs or returns anything else fails closed with an
  `:invalid_scenario` error whose details name the `:redact_hook` stage, and
  nothing is written. A final scan of both files runs after everything else; a hit,
  or a named character reference the scan cannot decode, is an `:invalid_scenario`
  error naming the `:verify` stage.

  ## Rendering

  The command renders Scenarios without starting the host application. A host
  whose components need a running endpoint gets a typed `:render_failed` error,
  not a crash. Selectors are strings made of a Book id, a Story id (which may
  contain `/`) and a Scenario id, compared exactly against `Fablebook.Catalog`.
  """

  alias Fablebook.Error

  @type context :: %{
          ids: %{required(String.t()) => String.t()},
          entry: map(),
          markup: String.t(),
          render_digest: String.t(),
          project_root: String.t()
        }

  @type enrichment :: %{
          optional(:task) => String.t(),
          optional(:situation) => %{optional(String.t()) => term()},
          optional(:citations) => [%{optional(String.t()) => term()}],
          optional(:checks) => %{optional(String.t()) => String.t()},
          optional(:fields) => %{optional(String.t()) => term()},
          optional(:markdown) => %{
            optional(:task) => iodata(),
            optional(:situation_note) => iodata(),
            optional(:evidence) => iodata(),
            optional(:checks) => iodata()
          }
        }

  @callback enrich(context()) :: {:ok, enrichment()} | {:error, Error.t()}
  @callback root() :: Path.t()

  @optional_callbacks enrich: 1, root: 0
end
