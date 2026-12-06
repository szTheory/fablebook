defmodule Fablebook.Test.TierSweepCase do
  @moduledoc false

  use ExUnit.CaseTemplate

  alias Fablebook.Test.TierSweepSupport

  using do
    quote do
      import Fablebook.Test.TierSweepSupport

      @compile {:no_warn_undefined, :xref}

      Code.ensure_loaded?(Fablebook.Credo.BannedCalls) ||
        Code.require_file(Path.expand("../../credo/checks/banned_calls.ex", __DIR__))
    end
  end

  setup_all do
    {:ok, graph: TierSweepSupport.setup_graph()}
  end
end
