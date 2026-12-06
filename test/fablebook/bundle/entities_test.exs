defmodule Fablebook.Bundle.EntitiesTest do
  use ExUnit.Case, async: true
  use ExUnitProperties

  alias Fablebook.Bundle.Entities
  alias Fablebook.Test.Work

  @decode_work_budget_reductions 5_000_000
  @adversarial String.duplicate("&#", 65_536)

  @decodes [
    {"&amp;", "&"},
    {"&lt;&gt;", "<>"},
    {"&quot;&apos;", "\"'"},
    {"&nbsp;", "\u00A0"},
    {"&colon;", ":"},
    {"&Tab;&NewLine;", "\t\n"},
    {"&sol;", "/"},
    {"&bsol;&equals;&period;&lowbar;&UnderBar;", "\\=.__"},
    {"&comma;&semi;&lpar;&rpar;&num;&excl;&quest;&commat;", ",;()#!?@"},
    {"&ast;&midast;&plus;&lsqb;&lbrack;&rsqb;&rbrack;", "**+[[]]"},
    {"&lcub;&lbrace;&rcub;&rbrace;&verbar;&vert;&VerticalLine;", "{{}}|||"},
    {"&percnt;&dollar;&Hat;&grave;&DiacriticalGrave;", "%$^``"},
    {"&AMP;&LT;&GT;&QUOT;&NonBreakingSpace;", "&<>\"\u00A0"},
    {"&tilde;&mdash;&ndash;&hellip;&copy;&rarr;", "\u02DC\u2014\u2013\u2026\u00A9\u2192"},
    {"&#106;", "j"},
    {"&#106", "j"},
    {"&#x6A;", "j"},
    {"&#X6a;", "j"},
    {"&#128512;", "\u{1F600}"}
  ]

  @kept [
    "&unknown;",
    "&amp",
    "&#;",
    "&#x;",
    "&#0;",
    "&#xD800;",
    "&#1114112;",
    "&#123456789012;",
    "&",
    "a & b",
    "&#xZZ;"
  ]

  for {input, expected} <- @decodes do
    test "decodes #{inspect(input)}" do
      assert Entities.decode(unquote(input)) == unquote(expected)
    end
  end

  for input <- @kept do
    test "keeps #{inspect(input)} as written" do
      assert Entities.decode(unquote(input)) == unquote(input)
    end
  end

  test "leading zeros do not hide a numeric reference" do
    assert Entities.decode("a&#000000058;b") == "a:b"
    assert Entities.decode("a&#x00000003a;b") == "a:b"
    assert Entities.decode("a&#0000000000000000000061;b") == "a=b"
  end

  test "a numeric reference that cannot be decoded is reported" do
    assert Entities.unknown_reference?("x&#0;y")
    assert Entities.unknown_reference?("x&#00000000;y")
    assert Entities.unknown_reference?("x&#12345678901;y")
    assert Entities.unknown_reference?("x&#xD800;y")
    assert Entities.unknown_reference?("x&#x110000;y")
    refute Entities.unknown_reference?("x&#000000058;y &#x00000003a;")
    refute Entities.unknown_reference?("&#abc; &#x; &amp;#58;")
  end

  test "a legacy reference without a semicolon is reported, as a browser decodes it" do
    for input <- [
          "ab&quotcd",
          "password&quot=x",
          "a&QUOT b",
          "&amp",
          "x&notit",
          "&copy 2026",
          "&parameter"
        ] do
      assert Entities.unknown_reference?(input), input
    end

    refute Entities.unknown_reference?("&quot; &amp; &copy; &lt;")
  end

  test "a numeric reference in the Windows-1252 range is reported" do
    assert Entities.unknown_reference?("price&#128;1")
    assert Entities.unknown_reference?("&#x9F;")
    refute Entities.unknown_reference?("&#127; &#160;")
  end

  test "an unknown named reference is reported and a known one is not" do
    assert Entities.unknown_reference?("pass&unknownref;word")
    assert Entities.unknown_reference?("&amp; &zz9;")
    refute Entities.unknown_reference?("a &amp; b &mdash; &#47; &#x2F;")
    refute Entities.unknown_reference?("AT&amp;T; & ;&;")
    refute Entities.unknown_reference?("&9abc; R&D AT&T &amp; &amp;")
  end

  test "decoding is a single pass" do
    assert Entities.decode("&amp;lt;") == "&lt;"
  end

  test "escapes by context" do
    assert Entities.escape(~s(a & <b> "c"), :text) == ~s(a &amp; &lt;b&gt; "c")
    assert Entities.escape(~s(a & <b> "c"), :attr) == "a &amp; &lt;b&gt; &quot;c&quot;"
  end

  property "decode inverts escape" do
    check all(
            text <- StreamData.string(:printable, max_length: 60),
            kind <- StreamData.member_of([:text, :attr]),
            max_runs: 100
          ) do
      assert Entities.decode(Entities.escape(text, kind)) == text
    end
  end

  test "adversarial input decodes within the reductions budget" do
    Work.assert_work_within(
      fn -> Entities.decode(@adversarial) end,
      @decode_work_budget_reductions
    )
  end

  test "a stand-in spending more than the decode budget is rejected" do
    assert_raise ExUnit.AssertionError, fn ->
      Work.assert_work_within(
        fn -> Work.burn(@decode_work_budget_reductions + 1_000_000) end,
        @decode_work_budget_reductions
      )
    end
  end

  test "the real decode is rejected under a tiny budget" do
    assert_raise ExUnit.AssertionError, fn ->
      Work.assert_work_within(fn -> Entities.decode(@adversarial) end, 100_000)
    end
  end
end
