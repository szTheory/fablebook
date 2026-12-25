defmodule OperatorHost.Components.StopScreen do
  @moduledoc false

  use Phoenix.Component

  attr(:screen, :atom, default: :stop)
  attr(:state, :atom, default: :next_stop)
  attr(:scheme, :string, required: true)
  attr(:case_id, :string, required: true)
  attr(:citations, :list, required: true)
  attr(:label, :string, default: nil)
  attr(:address, :string, default: nil)
  attr(:recipient, :string, default: nil)
  attr(:window, :string, default: nil)
  attr(:load, :string, default: nil)
  attr(:weight, :string, default: nil)
  attr(:shipment, :string, default: nil)
  attr(:instruction, :list, default: [])
  attr(:status, :string, default: nil)
  attr(:lane, :list, default: [])
  attr(:primary, :map, default: nil)
  attr(:secondary, :map, default: nil)
  attr(:message, :map, default: nil)
  attr(:skeletons, :boolean, default: false)
  attr(:title, :string, default: nil)
  attr(:summary, :string, default: nil)
  attr(:reasons, :list, default: [])

  def stop(%{screen: :hand_over} = assigns),
    do: OperatorHost.Components.HandOver.hand_over(assigns)

  def stop(%{screen: :failed} = assigns),
    do: OperatorHost.Components.FailedReason.failed_reason(assigns)

  def stop(assigns) do
    ~H"""
    <div
      class="lx-driver-screen"
      data-screen="stop"
      data-state={@state}
      data-scheme={@scheme}
      data-case-id={@case_id}
      data-source-ref={citation_pointer(@citations)}
      aria-busy={if @state == :loading, do: "true", else: nil}
    >
      <div class="lx-driver-frame">
        <div :if={@label} class="lx-driver-top">
          <p class="lx-driver-label">{@label}</p>
        </div>

        <div
          :if={@state not in [:empty, :completed, :loading, :error, :offline]}
          class="lx-driver-map"
          aria-hidden="true"
        >
        </div>

        <div class="lx-driver-body">
          <div :if={@message} class="lx-driver-message" role={@message[:role]}>
            <h1 class="lx-driver-title">{@message.title}</h1>
            <p class="lx-driver-body-copy">{@message.body}</p>
          </div>

          <h1 :if={@address && @message == nil} class="lx-driver-title">{@address}</h1>

          <p :if={@recipient} class="lx-driver-recipient">{@recipient}</p>
          <p :if={@window} class="lx-driver-window">{@window}</p>

          <p :for={line <- @instruction} class="lx-driver-instruction" lang={line.lang}>
            {line.text}
          </p>

          <p :if={@load || @weight || @shipment} class="lx-driver-load">
            <span :if={@load}>{@load}</span>
            <span :if={@weight}>{@weight}</span>
            <span :if={@shipment} class="lx-driver-id">{@shipment}</span>
          </p>

          <span :if={@status} class="lx-driver-status">{@status}</span>

          <div :if={@lane != []} class="lx-driver-lane" aria-hidden="true">
            <span :for={stop <- @lane} class="lx-driver-stop" data-stop={stop}></span>
          </div>

          <div :if={@skeletons} class="lx-driver-skeletons" aria-hidden="true">
            <span class="lx-driver-bar" data-bar="address"></span>
            <span class="lx-driver-bar" data-bar="instruction"></span>
            <div class="lx-driver-lane">
              <span :for={_ <- 1..5} class="lx-driver-stop" data-stop="skeleton"></span>
            </div>
            <span class="lx-driver-bar" data-bar="button"></span>
          </div>

          <button
            :if={@primary}
            type="button"
            class="lx-driver-primary"
            aria-disabled="true"
            tabindex="-1"
            lang={@primary[:lang]}
          >
            {@primary.label}
          </button>

          <button
            :if={@secondary}
            type="button"
            class="lx-driver-secondary"
            aria-disabled="true"
            tabindex="-1"
            lang={@secondary[:lang]}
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
