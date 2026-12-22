defmodule Fablebook.Canon.Entry do
  @moduledoc false

  alias Fablebook.Error

  @kinds ~w(term persona job twin rule section journey voice tone)
  @statuses ~w(confirmed assumed proposal)
  @message "Canon entry is invalid"

  @enforce_keys [:id, :kind, :status, :owner, :reviewed, :file, :data, :body]
  defstruct [
    :id,
    :kind,
    :status,
    :owner,
    :reviewed,
    :layer,
    :file,
    :data,
    :body,
    key_lines: %{}
  ]

  @type t :: %__MODULE__{
          id: String.t(),
          kind: String.t(),
          status: String.t(),
          owner: String.t(),
          reviewed: Date.t(),
          layer: String.t() | nil,
          file: String.t(),
          data: map(),
          body: binary(),
          key_lines: %{optional(String.t()) => pos_integer()}
        }

  @spec kinds() :: [String.t()]
  def kinds, do: @kinds

  @spec statuses() :: [String.t()]
  def statuses, do: @statuses

  @spec from_frontmatter(map(), String.t()) :: {:ok, t()} | {:error, Error.t()}
  def from_frontmatter(%{data: data, key_lines: key_lines, body: body}, file) do
    with {:ok, kind} <- field(data, key_lines, file, "kind"),
         :ok <- member(kind, "kind", @kinds, key_lines, file),
         {:ok, id} <- field(data, key_lines, file, "id"),
         :ok <- basename(id, key_lines, file),
         {:ok, status} <- field(data, key_lines, file, "status"),
         :ok <- member(status, "status", @statuses, key_lines, file),
         {:ok, owner} <- field(data, key_lines, file, "owner"),
         {:ok, reviewed} <- reviewed(data, key_lines, file) do
      {:ok,
       %__MODULE__{
         id: id,
         kind: kind,
         status: status,
         owner: owner,
         reviewed: reviewed,
         file: file,
         data: data,
         body: body,
         key_lines: key_lines
       }}
    end
  end

  @spec validate_set([t()]) :: :ok | {:error, Error.t()}
  def validate_set(entries) do
    entries
    |> Enum.reduce_while({%{}, %{}}, fn entry, {seen_ids, seen_titles} ->
      with :ok <- unique_id(entry, seen_ids),
           :ok <- unique_section_title(entry, seen_titles) do
        seen_titles = put_section_title(seen_titles, entry)
        {:cont, {Map.put(seen_ids, entry.id, entry), seen_titles}}
      else
        {:error, %Error{} = error} -> {:halt, {:error, error}}
      end
    end)
    |> case do
      {:error, %Error{} = failure} -> {:error, failure}
      {_seen_ids, _seen_titles} -> :ok
    end
  end

  defp unique_id(entry, seen_ids) do
    case Map.fetch(seen_ids, entry.id) do
      {:ok, first} -> {:error, duplicate(entry, first)}
      :error -> :ok
    end
  end

  defp unique_section_title(%{kind: "section", data: %{"title" => title}} = entry, seen_titles)
       when is_binary(title) and title != "" do
    case Map.fetch(seen_titles, title) do
      {:ok, first} -> {:error, duplicate_title(entry, first)}
      :error -> :ok
    end
  end

  defp unique_section_title(_entry, _seen_titles), do: :ok

  defp put_section_title(seen_titles, %{kind: "section", data: %{"title" => title}} = entry)
       when is_binary(title) and title != "",
       do: Map.put(seen_titles, title, entry)

  defp put_section_title(seen_titles, _entry), do: seen_titles

  @spec sort([t()]) :: [t()]
  def sort(entries) do
    Enum.sort_by(entries, fn entry -> {kind_index(entry.kind), entry.id} end)
  end

  defp kind_index(kind) do
    Enum.find_index(@kinds, &(&1 == kind)) || length(@kinds)
  end

  defp field(data, key_lines, file, key) do
    case Map.fetch(data, key) do
      {:ok, value} when is_binary(value) and value != "" -> {:ok, value}
      {:ok, value} -> error(file, key_lines, key, value, "Write #{key} as a nonempty string.")
      :error -> error(file, key_lines, key, nil, "Add the required key: #{key}.")
    end
  end

  defp member(value, key, allowed, key_lines, file) do
    if value in allowed,
      do: :ok,
      else: error(file, key_lines, key, value, "Use one of: #{Enum.join(allowed, ", ")}.")
  end

  defp basename(id, key_lines, file) do
    base = file |> Path.basename() |> String.replace_suffix(".md", "")

    if base == id do
      :ok
    else
      error(
        file,
        key_lines,
        "id",
        id,
        ~s(Rename the file to "#{id}.md" or write id: "#{base}".)
      )
    end
  end

  defp reviewed(data, key_lines, file) do
    with {:ok, text} <- field(data, key_lines, file, "reviewed") do
      case Date.from_iso8601(text) do
        {:ok, date} ->
          {:ok, date}

        {:error, _reason} ->
          error(
            file,
            key_lines,
            "reviewed",
            text,
            ~s(Write a calendar date: reviewed: "#{text}".)
          )
      end
    end
  end

  defp duplicate(entry, first) do
    Error.new(:canon_invalid, @message, %{
      file: entry.file,
      line: 1,
      key: "id",
      value: entry.id,
      fix: "Use a unique id; #{first.file} already declares #{entry.id}."
    })
  end

  defp duplicate_title(entry, first) do
    title = entry.data["title"]

    Error.new(:canon_invalid, @message, %{
      file: entry.file,
      line: 1,
      key: "title",
      value: title,
      fix:
        ~s(Use a unique Section title; #{first.file} already declares "#{title}". Rename or merge the Sections.)
    })
  end

  defp error(file, key_lines, key, value, fix) do
    {:error,
     Error.new(:canon_invalid, @message, %{
       file: file,
       line: Map.get(key_lines, key, 1),
       key: key,
       value: value,
       fix: fix
     })}
  end
end
