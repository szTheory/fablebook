defmodule Fablebook.BookLiveCspNonceTest do
  @moduledoc false

  use ExUnit.Case, async: true

  alias Fablebook.BookLive

  @book Fablebook.CatalogFixtures.ExplicitBook

  test "the dead render adopts a host-assigned csp_nonce" do
    socket = %Phoenix.LiveView.Socket{
      private: %{live_temp: %{}, assign_new: {%{csp_nonce: "nonce-abc"}, []}}
    }

    {:ok, socket} = BookLive.mount(%{}, %{"book" => @book}, socket)

    assert socket.assigns.csp_nonce == "nonce-abc"
  end

  test "the dead render leaves csp_nonce nil when no host assigns one" do
    {:ok, socket} = BookLive.mount(%{}, %{"book" => @book}, %Phoenix.LiveView.Socket{})

    assert socket.assigns.csp_nonce == nil
  end
end
