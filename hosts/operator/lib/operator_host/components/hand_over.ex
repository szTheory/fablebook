defmodule OperatorHost.Components.HandOver do
  @moduledoc false

  use Phoenix.Component

  attr(:scheme, :string, required: true)
  attr(:case_id, :string, required: true)
  attr(:citations, :list, required: true)
  attr(:title, :string, required: true)
  attr(:summary, :string, required: true)
  attr(:recipient, :string, default: nil)
  attr(:address, :string, default: nil)
  attr(:load, :string, default: nil)
  attr(:shipment, :string, default: nil)
  attr(:primary, :map, required: true)
  attr(:secondary, :map, required: true)

  def hand_over(assigns) do
    ~H"""
    <div
      class="lx-driver-screen"
      data-screen="hand_over"
      data-state="hand_over"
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
          <p :if={@recipient} class="lx-driver-recipient">{@recipient}</p>
          <p :if={@address} class="lx-driver-window">{@address}</p>
          <p class="lx-driver-body-copy">{@summary}</p>

          <p :if={@load || @shipment} class="lx-driver-load">
            <span :if={@load}>{@load}</span>
            <span :if={@shipment} class="lx-driver-id">{@shipment}</span>
          </p>

          <div class="lx-driver-signature" aria-hidden="true"></div>

          <button
            type="button"
            class="lx-driver-primary"
            aria-disabled="true"
            tabindex="-1"
          >
            {@primary.label}
          </button>

          <button
            type="button"
            class="lx-driver-secondary"
            aria-disabled="true"
            tabindex="-1"
          >
            {@secondary.label}
          </button>
        </div>
      </div>
    </div>
    """
  end

  defp citation_pointer([%{pointer: pointer} | _rest]) when is_binary(pointer), do: pointer
  defp citation_pointer(_citations), do: nil
end
