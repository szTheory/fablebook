defmodule OperatorHost.Components.FailedReason do
  @moduledoc false

  use Phoenix.Component

  attr(:scheme, :string, required: true)
  attr(:case_id, :string, required: true)
  attr(:citations, :list, required: true)
  attr(:title, :string, required: true)
  attr(:reasons, :list, required: true)

  def failed_reason(assigns) do
    ~H"""
    <div
      class="lx-driver-screen"
      data-screen="failed"
      data-state="failed"
      data-scheme={@scheme}
      data-case-id={@case_id}
      data-source-ref={citation_pointer(@citations)}
    >
      <div class="lx-driver-frame">
        <div class="lx-driver-top">
          <h1 class="lx-driver-title">{@title}</h1>
        </div>

        <div class="lx-driver-map" aria-hidden="true"></div>

        <div class="lx-driver-body">
          <button
            :for={reason <- @reasons}
            type="button"
            class="lx-driver-reason"
            aria-disabled="true"
            tabindex="-1"
          >
            {reason}
          </button>
        </div>
      </div>
    </div>
    """
  end

  defp citation_pointer([%{pointer: pointer} | _rest]) when is_binary(pointer), do: pointer
  defp citation_pointer(_citations), do: nil
end
