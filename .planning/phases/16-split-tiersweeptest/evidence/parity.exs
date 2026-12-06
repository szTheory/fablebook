[out | files] = System.argv()
ExUnit.start(autorun: false)
ExUnit.configure(autorun: false)

modules =
  for f <- files, {mod, _bin} <- Code.require_file(f), function_exported?(mod, :__ex_unit__, 0), do: mod

drop = [:file, :line, :module, :test, :test_type, :describe, :describe_line, :async, :registered, :tmp_dir_path]

rows =
  for mod <- modules, t <- mod.__ex_unit__().tests do
    tags = t.tags |> Map.drop(drop) |> Enum.sort() |> inspect(limit: :infinity, printable_limit: :infinity)
    "#{inspect(mod)}\t#{t.name}\t#{tags}\t#{Map.get(t.tags, :tmp_dir) == true}"
  end

File.write!(out, Enum.sort(rows) |> Enum.join("\n") |> Kernel.<>("\n"))
IO.puts("#{length(rows)} tests, #{length(modules)} modules")
