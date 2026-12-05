defmodule Fablebook.HTML.TokenizerTest do
  use ExUnit.Case, async: true
  use ExUnitProperties

  @moduletag timeout: 2_000

  alias Fablebook.HTML.Tokenizer
  alias Fablebook.Test.HTMLGenerators

  @source Path.expand("../../../lib/fablebook/html/tokenizer.ex", __DIR__)
  @style "sty" <> "le"
  @voids HTMLGenerators.void_elements()

  @rejections [
    {"a bare less-than in text", "stray_lt_in_text", "a < b", :stray_lt},
    {"less-than before a digit", "stray_lt_digit", "<p>x</p><3", :stray_lt},
    {"less-than before a space", "stray_lt_space", "< p>", :stray_lt},
    {"less-than at end of input", "stray_lt_eof", "<p>x</p><", :stray_lt},
    {"doctype in upper case", "doctype_upper", "<!DOCTYPE html>", :doctype},
    {"doctype in mixed case", "doctype_mixed", "<!DocType html>", :doctype},
    {"cdata section", "cdata", "<![CDATA[x]]>", :cdata},
    {"processing instruction", "pi", "<?x?>", :bogus_comment},
    {"empty close tag", "empty_close", "</>", :bogus_comment},
    {"close tag with a space", "space_close", "</ x>", :bogus_comment},
    {"comment opening with greater-than", "comment_gt", "<!-->x", :bogus_comment},
    {"comment opening with dash greater-than", "comment_dash_gt", "<!--->x", :bogus_comment},
    {"comment closed by dash dash bang", "comment_bang", "<!--a--!>b-->", :bogus_comment},
    {"comment nesting a comment opener", "comment_nested", "<!--a<!--b-->", :bogus_comment},
    {"bang declaration", "bang_decl", "<!x>", :bogus_comment},
    {"duplicate attribute", "dup_attr", ~s(<a class="x" class="y">), :duplicate_attribute},
    {"duplicate attribute after lowercasing", "dup_attr_case", ~s(<a class="x" CLASS="y">),
     :duplicate_attribute},
    {"input ends inside a tag", "eof_tag", "<div class", :unterminated},
    {"input ends inside a quoted value", "eof_quote", ~s(<div class="x), :unterminated},
    {"input ends inside a comment", "eof_comment", "<!-- x", :unterminated},
    {"input ends inside a raw-text element", "eof_script", "<script>x", :unterminated},
    {"input ends inside a close tag", "eof_close", "</div", :unterminated},
    {"close tag carrying attributes", "close_attrs", ~s(</div class="x">), :invalid_tag},
    {"tag name with an underscore", "tag_underscore", "<a_b>", :invalid_tag},
    {"close tag name starting with a digit", "close_digit", "</3>", :invalid_tag},
    {"attribute glued to the previous quoted value", "glued_attr", ~s(<a class="x"id="y">),
     :invalid_attribute},
    {"empty unquoted value", "empty_unquoted", "<a class=>", :invalid_attribute},
    {"quote inside an unquoted value", "quote_unquoted", ~s(<a class=x"y>), :invalid_attribute},
    {"stray slash inside a tag", "stray_slash", "<a / class=x>", :invalid_attribute},
    {"NUL byte", "nul", "<p>a" <> <<0>> <> "b</p>", :invalid_utf8},
    {"invalid UTF-8", "bad_utf8", "<p>" <> <<255>> <> "</p>", :invalid_utf8},
    {"comment opener hidden inside raw text", "script_comment", "<script><!--</script>",
     :bogus_comment}
  ]

  for {what, mutant, input, reason} <- @rejections do
    test "fails closed on #{what} (kills mutant #{mutant})" do
      assert Tokenizer.tokenize(unquote(input)) == {:error, unquote(reason)}
    end
  end

  test "fails closed on input over the byte cap (kills mutant byte_cap_removed)" do
    assert {:ok, _} = Tokenizer.tokenize(String.duplicate("a", 131_072))
    assert Tokenizer.tokenize(String.duplicate("a", 131_073)) == {:error, :too_large}
  end

  test "fails closed on more tokens than the cap (kills mutant token_cap_off_by_one)" do
    input = String.duplicate("<a>", 5)
    assert {:ok, tokens} = Tokenizer.tokenize(input, max_tokens: 5)
    assert length(tokens) == 5
    assert Tokenizer.tokenize(input, max_tokens: 4) == {:error, :too_many_tokens}
    assert Tokenizer.tokenize("<a>t", max_tokens: 1) == {:error, :too_many_tokens}
  end

  test "the default token cap sits above what the byte cap can produce" do
    input = String.duplicate("<a>", div(131_072, 3))
    assert {:ok, tokens} = Tokenizer.tokenize(input)
    assert length(tokens) < 65_536
  end

  test "non-binary input is rejected" do
    assert Tokenizer.tokenize(nil) == {:error, :invalid_utf8}
  end

  describe "accepted grammar" do
    test "quoted values may hold greater-than, less-than and the other quote" do
      assert {:ok, [{:open, "a", [{"title", "x > y < z"}, {"alt", ~s(say "hi")}], false}]} =
               Tokenizer.tokenize(~s(<a title="x > y < z" alt='say "hi"'>))
    end

    test "unquoted, boolean and upper-case forms" do
      assert {:ok, [{:open, "input", [{"type", "text"}, {"disabled", nil}], false}]} =
               Tokenizer.tokenize("<INPUT TYPE=text DISABLED>")
    end

    test "void elements with and without a slash" do
      assert {:ok, [{:open, "br", [], false}, {:open, "br", [], true}]} =
               Tokenizer.tokenize("<br><br/>")
    end

    test "entities are never decoded" do
      assert {:ok, [{:text, "a &amp; b &#60;"}]} = Tokenizer.tokenize("a &amp; b &#60;")
    end

    test "comments are kept as tokens" do
      assert {:ok, [{:comment, " x "}, {:text, "t"}]} = Tokenizer.tokenize("<!-- x -->t")
    end

    test "raw-text elements keep their content as one text token" do
      for name <- ["script", @style] do
        input = "<#{name}>if (a < b) { x('</p>') }</#{String.upcase(name)}>"

        assert {:ok,
                [{:open, ^name, [], false}, {:text, "if (a < b) { x('</p>') }"}, {:close, ^name}]} =
                 Tokenizer.tokenize(input)
      end
    end

    test "a close tag prefix does not end a raw-text element" do
      assert {:ok, [_, {:text, "a</scripts>b"}, {:close, "script"}]} =
               Tokenizer.tokenize("<script>a</scripts>b</script>")
    end
  end

  property "agrees with the lazy_html oracle on generated balanced markup" do
    check all(markup <- HTMLGenerators.fragment(), max_runs: 100) do
      assert {:ok, tokens} = Tokenizer.tokenize(markup)
      assert fold(tokens) == oracle(markup)
    end
  end

  property "re-tokenizing the serialization returns the same tokens" do
    check all(markup <- HTMLGenerators.fragment(), max_runs: 100) do
      assert {:ok, tokens} = Tokenizer.tokenize(markup)
      assert Tokenizer.tokenize(Tokenizer.serialize(tokens)) == {:ok, tokens}
    end
  end

  test "accepted table inputs round trip" do
    inputs = [
      ~s(<a title="x > y" alt='a"b' hidden class=z>t</a>),
      "<br/><!-- c --><p>x</p>",
      "<script>a < b</script>t"
    ]

    for input <- inputs do
      assert {:ok, tokens} = Tokenizer.tokenize(input)
      assert Tokenizer.tokenize(Tokenizer.serialize(tokens)) == {:ok, tokens}
    end
  end

  test "the tokenizer source uses no regular expression and spells no style element" do
    code =
      @source
      |> File.read!()
      |> String.split("\n")
      |> Enum.reject(&String.starts_with?(String.trim_leading(&1), "#"))
      |> Enum.join("\n")

    refute code =~ "Regex"
    refute code =~ "~r"
    refute code =~ ":re."
    refute code =~ ~s("#{@style}")
  end

  defp fold(tokens) do
    {nodes, []} = fold_nodes(tokens, [])
    merge_text(nodes)
  end

  defp fold_nodes([], acc), do: {Enum.reverse(acc), []}
  defp fold_nodes([{:close, _} | _] = rest, acc), do: {Enum.reverse(acc), rest}
  defp fold_nodes([{:comment, _} | rest], acc), do: fold_nodes(rest, acc)
  defp fold_nodes([{:text, text} | rest], acc), do: fold_nodes(rest, [text | acc])

  defp fold_nodes([{:open, name, attrs, _} | rest], acc) when name in @voids,
    do: fold_nodes(rest, [{name, normalize(attrs), []} | acc])

  defp fold_nodes([{:open, name, attrs, _} | rest], acc) do
    {children, [{:close, ^name} | rest]} = fold_nodes(rest, [])
    fold_nodes(rest, [{name, normalize(attrs), merge_text(children)} | acc])
  end

  defp normalize(attrs), do: Enum.map(attrs, fn {name, value} -> {name, value || ""} end)

  defp oracle(markup) do
    markup |> LazyHTML.from_fragment() |> LazyHTML.to_tree() |> strip() |> merge_text()
  end

  defp strip(nodes) do
    for node <- nodes, not match?({:comment, _}, node) do
      case node do
        {name, attrs, children} -> {name, attrs, children |> strip() |> merge_text()}
        text -> text
      end
    end
  end

  defp merge_text(nodes) do
    nodes
    |> Enum.chunk_by(&is_binary/1)
    |> Enum.flat_map(fn
      [text | _] = run when is_binary(text) -> [Enum.join(run)]
      run -> run
    end)
  end
end
