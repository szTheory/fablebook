defmodule Fablebook.Bundle.Contract do
  @moduledoc false

  alias Fablebook.ComponentInfo

  @spec derive(map()) :: map()
  def derive(%{subject: %{kind: :component, module: module, function: function, arity: 1}})
      when is_atom(module) and is_atom(function) do
    case ComponentInfo.fetch(module, function) do
      {:ok, %{status: :present, attrs: attrs, slots: slots}} when attrs != [] or slots != [] ->
        present(module, function, attrs, slots)

      _ ->
        missing()
    end
  end

  def derive(_entry), do: missing()

  defp present(module, function, attrs, slots) do
    %{
      "status" => "present",
      "declaration" => %{
        "component" => "#{inspect(module)}.#{function}/1",
        "doc" => function_doc(module, function),
        "attrs" => Enum.map(attrs, &attr/1),
        "slots" => Enum.map(slots, &slot/1)
      }
    }
  end

  defp missing, do: %{"status" => "missing", "declaration" => :null}

  defp attr(attr) do
    %{
      "name" => Atom.to_string(attr.name),
      "type" => type(attr.type),
      "required" => attr.required,
      "doc" => doc(attr.doc)
    }
  end

  defp slot(slot) do
    %{
      "name" => Atom.to_string(slot.name),
      "required" => slot.required,
      "doc" => doc(slot.doc),
      "attrs" => Enum.map(slot.attrs, &attr/1)
    }
  end

  defp type(type) when is_atom(type), do: Atom.to_string(type)
  defp type(type), do: inspect(type)

  defp doc(doc) when is_binary(doc), do: doc
  defp doc(_doc), do: :null

  defp function_doc(module, function) do
    with {:docs_v1, _anno, _language, _format, _moduledoc, _metadata, entries} <-
           Code.fetch_docs(module),
         {_key, _line, _signatures, %{"en" => text}, _meta} when is_binary(text) <-
           Enum.find(entries, &function_entry?(&1, function)) do
      text
      |> String.split(~r/(?:\A|\n+)## (?:Attributes|Slots)\n/, parts: 2)
      |> hd()
      |> String.trim()
      |> blank_to_null()
    else
      _ -> :null
    end
  rescue
    _exception -> :null
  catch
    _kind, _reason -> :null
  end

  defp blank_to_null(""), do: :null
  defp blank_to_null(text), do: text

  defp function_entry?({{:function, function, 1}, _line, _signatures, _doc, _meta}, function),
    do: true

  defp function_entry?(_entry, _function), do: false
end
