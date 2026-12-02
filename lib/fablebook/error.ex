defmodule Fablebook.Error do
  @moduledoc """
  Closed error value returned by Fablebook catalog and rendering boundaries.

  `type` identifies a documented failure, `message` gives a concise explanation,
  and `details` carries structured context for callers that need to handle it.
  """

  @types [
    :story_not_found,
    :scenario_not_found,
    :invalid_scenario,
    :invalid_attrs,
    :render_failed,
    :render_timeout,
    :render_memory_exceeded,
    :cast_failed,
    :state_too_large,
    :invalid_canvas_token,
    :path_rejected,
    :unsupported_subject,
    :canon_invalid,
    :broken_citation,
    :invalid_token_set,
    :evidence_missing,
    :evidence_stale,
    :budget_exceeded,
    :manifest_drift
  ]

  @enforce_keys [:type, :message, :details]
  defexception [:type, :message, :details]

  @type type ::
          :story_not_found
          | :scenario_not_found
          | :invalid_scenario
          | :invalid_attrs
          | :render_failed
          | :render_timeout
          | :render_memory_exceeded
          | :cast_failed
          | :state_too_large
          | :invalid_canvas_token
          | :path_rejected
          | :unsupported_subject
          | :canon_invalid
          | :broken_citation
          | :invalid_token_set
          | :evidence_missing
          | :evidence_stale
          | :budget_exceeded
          | :manifest_drift

  @type t :: %__MODULE__{type: type(), message: String.t(), details: map()}

  @doc false
  def types, do: @types

  @doc false
  def new(type, message, details \\ %{})

  def new(type, message, details)
      when type in @types and is_binary(message) and is_map(details) do
    %__MODULE__{type: type, message: message, details: details}
  end

  def new(type, message, details) do
    raise ArgumentError,
          "invalid Fablebook.Error fields: #{inspect({type, message, details})}"
  end
end
