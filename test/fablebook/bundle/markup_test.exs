defmodule Fablebook.Bundle.MarkupTest do
  use ExUnit.Case, async: true

  alias Fablebook.Bundle.Markup
  alias Fablebook.Bundle.Redact
  alias Fablebook.Error
  alias Fablebook.HTML.Tokenizer
  alias Fablebook.Test.Work

  @sanitize_work_budget_reductions 100_000_000

  @golden_path Path.expand(
                 "../../../hosts/operator/test/fixtures/bundles/failed_shipment.md",
                 __DIR__
               )
  @v08_tags ~w(div main article header p h1 dl dt dd section h2 span footer button)
  @v08_attributes ~w(aria-disabled aria-label class data-screen data-tone role type)
  @narrow %{tags: @v08_tags, attributes: @v08_attributes, unlisted_attributes: :reject}

  setup_all do
    [_, golden] = Regex.run(~r/```html\n(.*?)\n```\n/s, File.read!(@golden_path))
    {:ok, golden: golden}
  end

  describe "tracer: raw render to golden bytes" do
    test "noisy markup sanitizes to the golden bytes", %{golden: golden} do
      noisy =
        golden
        |> String.replace(
          ~s(<div class="operator-preview"),
          ~s(<div id="x" data-phx-session="s" data-phx-csrf-token="t" class="operator-preview")
        )
        |> String.replace("><", ">\n \t <")
        |> String.replace("\n", "\r\n")

      assert {:ok, ^golden} = Markup.sanitize(noisy, policy: @narrow)
    end

    test "sanitizing the golden markup is the identity", %{golden: golden} do
      assert {:ok, ^golden} = Markup.sanitize(golden, policy: @narrow)
    end

    test "a tag outside the narrow policy fails closed" do
      assert {:error, %Error{type: :render_failed}} =
               Markup.sanitize("<div><table></table></div>", policy: @narrow)
    end

    test "tokenize then serialize of the golden markup is the identity", %{golden: golden} do
      assert {:ok, tokens} = Tokenizer.tokenize(golden)
      assert Tokenizer.serialize(tokens) == golden
    end
  end

  @generic_tags ~w(
    div main article header footer section aside nav h1 h2 h3 h4 h5 h6 p span a ul ol li dl dt dd
    table thead tbody tfoot tr th td caption figure figcaption img button label input select option
    textarea form fieldset legend details summary time small strong em b i u code pre blockquote br
    hr svg g path circle rect line polyline polygon
  )
  @generic_attributes ~w(
    class role alt title type name value for lang dir colspan rowspan scope disabled checked
    selected readonly required placeholder rows cols open datetime width height viewbox d fill
    stroke stroke-width cx cy r x y x1 y1 x2 y2 points
  )
  @style "sty" <> "le"
  @raw_text_like ~w(title xmp plaintext noembed)

  defp reason({:error, %Error{type: :render_failed, details: %{reason: reason}}}), do: reason

  describe "generic policy" do
    test "pins the tag and attribute lists" do
      policy = Markup.generic_policy()
      assert policy.tags == @generic_tags
      assert policy.attributes == @generic_attributes
      assert policy.attribute_prefixes == ["aria-", "data-"]
      assert policy.url_attributes == ["href", "src"]
      assert policy.unlisted_attributes == :drop
    end

    test "the v0.8 lists are a subset" do
      policy = Markup.generic_policy()
      assert @v08_tags -- policy.tags == []

      for name <- @v08_attributes do
        assert name in policy.attributes or
                 Enum.any?(policy.attribute_prefixes, &String.starts_with?(name, &1))
      end
    end

    test "leaves the golden markup unchanged", %{golden: golden} do
      assert {:ok, ^golden} = Markup.sanitize(golden)
    end

    test "raw-text-like elements are not allowed (kills mutant raw_text_element_admitted)" do
      refute Enum.any?(@raw_text_like, &(&1 in Markup.generic_policy().tags))

      for tag <- @raw_text_like do
        assert reason(Markup.sanitize("<#{tag}>x</#{tag}>")) == :tag_not_allowed
      end

      assert reason(Markup.sanitize("<script>x</script>")) == :tag_not_allowed
      assert reason(Markup.sanitize("<#{@style}>x</#{@style}>")) == :tag_not_allowed
    end

    test "a disallowed tag is named in the details without its content" do
      for markup <- ["<video>qzcontent</video>", "<p>qzcontent</p></video>"] do
        assert {:error, %Error{details: details} = error} = Markup.sanitize(markup)
        assert details == %{reason: :tag_not_allowed, tag: "video"}
        refute inspect(error) =~ "qzcontent"
      end
    end
  end

  @form_markup [
    {"form_dropped", "<form><p>x</p></form>"},
    {"textarea_dropped", ~s(<textarea rows="2" cols="40">plain &amp; text</textarea>)},
    {"details_dropped", "<details open><summary>More</summary><p>x</p></details>"},
    {"time_dropped", ~s(<time datetime="2026-12-05">5 December</time>)}
  ]

  for {mutant, input} <- @form_markup do
    test "the generic policy keeps #{inspect(input)} (kills mutant #{mutant})" do
      assert {:ok, unquote(input)} = Markup.sanitize(unquote(input))
    end
  end

  describe "form markup" do
    test "action, formaction, method and xlink:href are dropped (kills mutant form_target_kept)" do
      input =
        ~s(<form action="javascript:x" method="post">) <>
          ~s(<button type="submit" formaction="javascript:y">Go</button>) <>
          ~s(<svg><path xlink:href="javascript:z" d="M0 0"/></svg></form>)

      assert {:ok, out} = Markup.sanitize(input)

      assert out ==
               ~s(<form><button type="submit">Go</button><svg><path d="M0 0"/></svg></form>)
    end

    test "markup inside a textarea fails closed (kills mutant textarea_markup_admitted)" do
      for input <- [
            ~s|<textarea><p title="</textarea><img src=x onerror=alert(1)>">x</p></textarea>|,
            "<textarea>a<br>b</textarea>",
            "<textarea><textarea></textarea></textarea>"
          ] do
        assert reason(Markup.sanitize(input)) == :textarea_markup
      end
    end

    test "markup after a textarea closes is admitted" do
      assert {:ok, "<textarea>a</textarea><p>b</p>"} =
               Markup.sanitize("<textarea>a</textarea><p>b</p>")
    end

    test "a hidden csrf input inside a form keeps its value redacted and passes the final scan" do
      ctx = Redact.new()

      input =
        ~s(<form action="/orders" method="post">) <>
          ~s(<input type="hidden" name="_csrf_token" value="SECRET"></form>)

      assert {:ok, out} = Markup.sanitize(input, transform: Redact.transform(ctx))

      assert out ==
               ~s(<form><input type="hidden" name="_csrf_token" value="[redacted:token]"></form>)

      refute out =~ "SECRET"
      assert :ok = Redact.verify(ctx, [out])
    end
  end

  @dropped [
    {"id_kept", ~s(<p id="a">x</p>)},
    {"phx_prefix_kept", ~s(<p data-phx-ref="1">x</p>)},
    {"csrf_kept", ~s(<p data-csrf-token="t" _csrf_token="t">x</p>)},
    {"session_kept", ~s(<p phx-session="s" session-id="s" session-token="s" session="s">x</p>)},
    {"phx_static_kept", ~s(<p phx-static="s" phx-sticky="s">x</p>)},
    {"handler_kept", ~s|<p onclick="x()" onmouseover="y()">x</p>|},
    {"inline_style_kept", ~s(<p #{@style}="color: red">x</p>)},
    {"srcdoc_kept", ~s(<p srcdoc="x">x</p>)},
    {"comment_kept", "<p>x<!-- secret --></p>"}
  ]

  for {mutant, input} <- @dropped, policy <- [:narrow, :generic] do
    test "always dropped under the #{policy} policy (kills mutant #{mutant})" do
      policy =
        if unquote(policy) == :narrow, do: @narrow, else: Markup.generic_policy()

      assert {:ok, "<p>x</p>"} = Markup.sanitize(unquote(input), policy: policy)
    end
  end

  describe "attributes" do
    test "the narrow policy rejects an unlisted attribute" do
      assert reason(Markup.sanitize(~s(<p title="x">a</p>), policy: @narrow)) ==
               :attribute_not_allowed
    end

    test "the generic policy drops an unlisted attribute" do
      assert {:ok, "<p>a</p>"} = Markup.sanitize(~s(<p tabindex="1">a</p>))
    end

    test "prefixed attributes are kept" do
      assert {:ok, ~s(<p aria-label="a" data-x="b">c</p>)} =
               Markup.sanitize(~s(<p aria-label="a" data-x="b">c</p>))
    end
  end

  @urls [
    {"/orders/1", true},
    {"#top", true},
    {"?page=2", true},
    {"./a", true},
    {"orders/1", true},
    {"https://example.test/a", true},
    {"HTTP://example.test", true},
    {"mailto:a@example.test", true},
    {"tel:+100", true},
    {"javascript:alert(1)", false},
    {"JaVaScRiPt:alert(1)", false},
    {" java\tscript:alert(1)", false},
    {"&#106;avascript:alert(1)", false},
    {"&#x6A;avascript:alert(1)", false},
    {"javascript&colon;alert(1)", false},
    {"javascript&#000000058;alert(1)", false},
    {"javascript&#x00000003a;alert(1)", false},
    {"javascript&#12345678901;alert(1)", false},
    {"jav&Tab;ascript:alert(1)", false},
    {"data:text/html,x", false},
    {"vbscript:x", false},
    {":x", false}
  ]

  for {url, safe?} <- @urls do
    test "href #{inspect(url)} is #{if safe?, do: "kept", else: "dropped"} (kills mutant url_scheme_unchecked)" do
      assert {:ok, out} = Markup.sanitize(~s(<a href="#{unquote(url)}">x</a>))
      assert String.contains?(out, "href=") == unquote(safe?)
    end
  end

  test "a javascript URL spelled with numeric references is dropped from href" do
    assert {:ok, "<a>x</a>"} =
             Markup.sanitize(~s|<a href="&#106;&#97;&#118;&#97;script&#58;alert(1)">x</a>|)
  end

  describe "structure" do
    test "unbalanced tags fail closed" do
      for input <- ["<div>", "</div>", "<div></span>", "<div><p></div></p>"] do
        assert reason(Markup.sanitize(input)) == :unbalanced
      end
    end

    test "a closing void element and a self-closing container fail closed" do
      assert reason(Markup.sanitize("<br></br>")) == :unbalanced
      assert reason(Markup.sanitize("<div/>")) == :unbalanced
    end

    test "void elements and svg shapes may self-close" do
      assert {:ok, "<p>a<br/>b</p><svg><path d=\"M0 0\"/></svg>"} =
               Markup.sanitize("<p>a<br/>b</p><svg><path d=\"M0 0\"/></svg>")
    end

    test "depth 64 is accepted and 65 is rejected (kills mutant depth_off_by_one)" do
      nest = fn depth -> String.duplicate("<div>", depth) <> String.duplicate("</div>", depth) end
      assert {:ok, _} = Markup.sanitize(nest.(63))
      assert {:ok, _} = Markup.sanitize(nest.(64))
      assert reason(Markup.sanitize(nest.(65))) == :too_deep
    end

    test "tokenizer failures are typed" do
      assert reason(Markup.sanitize("<p>a < b</p>")) == :tokenize
    end

    test "non-binary and oversized input are invalid" do
      assert reason(Markup.sanitize(nil)) == :invalid_input
      assert reason(Markup.sanitize(String.duplicate("a", 131_073))) == :too_large
    end

    test "errors never carry the input" do
      assert {:error, %Error{message: message, details: details}} =
               Markup.sanitize("<p>secret-value<video></video></p>")

      refute inspect({message, details}) =~ "secret-value"
    end
  end

  describe "transform" do
    test "runs on kept text and attribute values after drops, in document order" do
      send_to = self()

      fun = fn value, context ->
        send(send_to, {:seen, value, context})
        {:ok, String.upcase(value)}
      end

      input = ~s(<p id="gone" class="c">a<!-- gone --> <b>b</b></p>)
      assert {:ok, ~s(<p class="C">A<b>B</b></p>)} = Markup.sanitize(input, transform: fun)

      assert_received {:seen, "c", %{kind: :attr, key: "class", field: nil}}
      assert_received {:seen, "a", %{kind: :text, key: :text_node}}
      refute_received {:seen, "gone", _}
    end

    test "each attribute carries its element's name attribute as the field" do
      send_to = self()

      fun = fn value, context ->
        send(send_to, {:seen, value, context})
        {:ok, value}
      end

      input = ~s(<input name="_csrf_token" value="v" disabled><input name value="w">)
      assert {:ok, ^input} = Markup.sanitize(input, transform: fun)

      assert_received {:seen, "_csrf_token", %{kind: :attr, key: "name", field: "_csrf_token"}}
      assert_received {:seen, "v", %{kind: :attr, key: "value", field: "_csrf_token"}}
      assert_received {:seen, "w", %{kind: :attr, key: "value", field: nil}}
      refute_received {:seen, nil, _}
    end

    test "an error is returned unchanged" do
      error = Error.new(:invalid_scenario, "stop", %{stage: :redact_hook})

      assert {:error, ^error} =
               Markup.sanitize("<p>a</p>", transform: fn _, _ -> {:error, error} end)
    end
  end

  @heaviest_input "<a href=\"" <> String.duplicate("&#x", 40_000) <> "\">x</a>"

  test "adversarial 128 KB inputs stay within the sanitize reductions budget" do
    inputs = [
      String.duplicate("<", 131_072),
      String.duplicate("<a ", 43_000),
      String.duplicate("&#", 65_000),
      @heaviest_input,
      String.duplicate("<p>", 43_000),
      String.duplicate("<!--", 32_000),
      "<p" <> Enum.map_join(1..20_000, &" a#{&1}") <> "></p>"
    ]

    for input <- inputs do
      Work.assert_work_within(
        fn ->
          result = Markup.sanitize(input)
          assert match?({:ok, _}, result) or match?({:error, _}, result)
        end,
        @sanitize_work_budget_reductions
      )
    end
  end

  test "a stand-in spending more than the sanitize budget is rejected" do
    assert_raise ExUnit.AssertionError, fn ->
      Work.assert_work_within(
        fn -> Work.burn(@sanitize_work_budget_reductions + 1_000_000) end,
        @sanitize_work_budget_reductions
      )
    end
  end

  test "the real sanitize call on the heaviest input is rejected under a tiny budget" do
    assert_raise ExUnit.AssertionError, fn ->
      Work.assert_work_within(fn -> Markup.sanitize(@heaviest_input) end, 1_000_000)
    end
  end
end
