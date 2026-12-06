defmodule Fablebook.Bundle.RedactTest do
  use ExUnit.Case, async: true
  use ExUnitProperties

  alias Fablebook.Bundle.{Entities, Markup, Redact}
  alias Fablebook.Error
  alias Fablebook.Test.SecretSamples
  alias Fablebook.Test.Work

  @golden_path Path.expand(
                 "../../../hosts/operator/test/fixtures/bundles/failed_shipment.md",
                 __DIR__
               )

  @mutants [
    {:path, "dropping the path rules lets an absolute private path through"},
    {:env, "dropping the env rule lets an injected secret value through"},
    {:"url-credentials", "dropping the url rule lets userinfo and query secrets through"},
    {:secret, "dropping the secret rule lets assignments, PEM bodies and addresses through"},
    {:token, "dropping the token rule lets provider tokens and bearer values through"}
  ]

  @negative_controls [
    {"sha256 digest", :crypto.hash(:sha256, "bundle") |> Base.encode16(case: :lower)},
    {"git revision", String.duplicate("a1b2c3d4e5", 4)},
    {"uuid", "123e4567-e89b-12d3-a456-426614174000"},
    {"localhost", "localhost"},
    {"locale", "en_US.UTF-8"},
    {"short version", "1.0"},
    {"prefixed version", "v1.0"},
    {"three part version", "1.2.3"},
    {"letter prefixed four part version", "v1.2.3.4"},
    {"timestamp", "2026-12-05T10:00:00+01:00"},
    {"admin route", "/admin/dev/fablebook"},
    {"admin url", "http://localhost:4000/admin/dev/fablebook?scenario=a"},
    {"loopback", "127.0.0.1"},
    {"unspecified address", "0.0.0.0"},
    {"relative lookalike", "docs/usr/readme and a/tmp/b"},
    {"bearer prose", "Bearer authentication is described below"},
    {"marker", "[redacted:path]"},
    {"home route", "/home"},
    {"root route", "/root"},
    {"lib route", "/lib and /home/"},
    {"token prose", "the token: primary"},
    {"design token prose", "Design token: ink"},
    {"token count", "est_tokens: 495 and tokens: 12"},
    {"named entities", "a &amp; b &mdash; c &copy; AT&amp;T;"}
  ]

  @credentials [
    {"basic authorization", "Authorization: Ba" <> "sic qzZm9vOmJhcg==",
     "Authorization: Basic [redacted:secret]"},
    {"bearer without a digit", "Authorization: Bea" <> "rer qzabcdefghijkl",
     "Authorization: Bearer [redacted:secret]"},
    {"digest", "authorization=Dig" <> "est qzresponse", "authorization=Digest [redacted:secret]"},
    {"proxy negotiate", "Proxy-Authorization: Nego" <> "tiate qzticket",
     "Proxy-Authorization: Negotiate [redacted:secret]"},
    {"schemeless authorization", "Authorization: qzrawcredential",
     "Authorization: [redacted:secret]"},
    {"secret key base", "SECRET_KEY" <> "_BASE=qzbasevalue1",
     "SECRET_KEY_BASE=[redacted:secret]"},
    {"secret key", "secret" <> "_key: qzkeyvalue", "secret_key: [redacted:secret]"},
    {"aws secret access key", "AWS_SECRET" <> "_ACCESS_KEY=qzaccessvalue",
     "AWS_SECRET_ACCESS_KEY=[redacted:secret]"},
    {"access key", "aws_access" <> "_key=qzaccesskey", "aws_access_key=[redacted:secret]"},
    {"hyphenated api key header", "x-api" <> "-key: qzheader", "x-api-key: [redacted:secret]"},
    {"hyphenated api key", "api" <> "-key=qzhyphen", "api-key=[redacted:secret]"},
    {"json access token", ~s({"access) <> ~s(_token":"qzabc123"}),
     ~s({"access_token":"[redacted:secret]"})},
    {"refresh token", "refresh" <> "_token: qzrefresh", "refresh_token: [redacted:secret]"},
    {"id token", "id" <> "_token=qzidtoken", "id_token=[redacted:secret]"},
    {"csrf token header", "x-csrf" <> "-token: qzcsrf", "x-csrf-token: [redacted:secret]"},
    {"bare token with a digit", "tok" <> "en: qzabc123", "token: [redacted:secret]"},
    {"quoted token", ~s('tok) <> ~s(en'="qz1value"), ~s('token'="[redacted:secret]")},
    {"private key", "private" <> "-key: qzprivate", "private-key: [redacted:secret]"},
    {"cookie", "Cookie: qzcookie", "Cookie: [redacted:secret]"}
  ]

  @redaction_work_budget_reductions 100_000_000

  @adversarial_prefixes [
    "Bearer ",
    "-----BEGIN A ",
    "eyJ",
    "AKIA",
    "://a:",
    "password=",
    "/usr",
    "file://",
    "token=",
    "C:\\",
    "\\\\",
    "1.1.1.",
    "xoxb-",
    "ghp_",
    "_csrf_token=",
    "Authorization: Basic ",
    "SECRET_KEY_BASE=",
    "x-api-key=",
    "token: 1",
    "-----BEGIN A -----",
    "-----BEGIN A -----<",
    "/home/a",
    " ",
    "a"
  ]

  defp ctx do
    Redact.new(
      env: SecretSamples.env(),
      cwd: SecretSamples.cwd(),
      build_path: SecretSamples.build_path()
    )
  end

  describe "new/1" do
    test "never reads the process environment" do
      System.put_env("FABLEBOOK_REDACT_PROBE_TOKEN", "probe-value-1234567")
      on_exit(fn -> System.delete_env("FABLEBOOK_REDACT_PROBE_TOKEN") end)

      assert Redact.string(Redact.new(), "x probe-value-1234567 y") == "x probe-value-1234567 y"
    end

    test "short or unrelated env values are never eligible" do
      ctx =
        Redact.new(
          env: %{"SOME_TOKEN" => "short", "LANG" => "en_US.UTF-8", "HOME_DIR" => "abcdefgh"}
        )

      assert Redact.string(ctx, "short en_US.UTF-8 abcdefgh") == "short en_US.UTF-8 abcdefgh"
    end

    test "env values replace longest first" do
      ctx = Redact.new(env: %{"A_SECRET" => "longvalue-123456", "B_SECRET" => "longvalue-12"})
      assert Redact.string(ctx, "x longvalue-123456 y") == "x [redacted:env] y"
    end

    test "an env value that occurs inside a marker is ignored so markers stay stable" do
      ctx = Redact.new(env: %{"A_SECRET" => "redacted"})
      assert Redact.string(ctx, "redacted [redacted:path]") == "redacted [redacted:path]"
    end

    test "identity values match whole words and skip common account names" do
      root = Redact.new(env: %{"USER" => "root", "HOSTNAME" => "Runner"})
      text = "<div class=root>the root cause on Runner</div>"

      assert Redact.string(root, text) == text

      deploy = Redact.new(env: %{"LOGNAME" => "deploy"})

      assert Redact.string(deploy, "deploy deployment redeploy deploy.") ==
               "[redacted:env] deployment redeploy [redacted:env]."
    end

    test "identity values need four bytes and secret values need eight" do
      ctx =
        Redact.new(
          env: %{
            "USER" => "abc",
            "LOGNAME" => "abcd",
            "SHORT_TOKEN" => "qz34567",
            "EXACT_TOKEN" => "qz345678"
          }
        )

      assert Redact.string(ctx, "abc abcd qz34567 qz345678") ==
               "abc [redacted:env] qz34567 [redacted:env]"
    end

    test "secret values still match inside longer words" do
      ctx = Redact.new(env: %{"A_SECRET" => "longvalue-123456", "USER" => "deploybot"})

      assert Redact.string(ctx, "xlongvalue-123456y deploybotx") ==
               "x[redacted:env]y deploybotx"
    end

    test "a relative or one byte cwd is not a literal" do
      ctx = Redact.new(cwd: "/", build_path: "relative/build")
      assert Redact.string(ctx, "/ relative/build") == "/ relative/build"
    end
  end

  describe "custom marker" do
    test "is fixed and matches no rule" do
      assert Redact.custom_marker() == "[redacted:custom]"
      assert Redact.detect(ctx(), Redact.custom_marker()) == []
    end
  end

  for {rule, mutant} <- @mutants do
    property "mutant #{rule}: #{mutant}" do
      rule = unquote(rule)

      check all({text, secret} <- SecretSamples.embedded(rule), max_runs: 100) do
        out = Redact.string(ctx(), text)

        refute out =~ secret
        assert out =~ "[redacted:#{rule}]"
        assert rule in Redact.detect(ctx(), text)
        refute String.contains?(out, "<")
      end
    end
  end

  property "redaction is idempotent over text embedding every rule class" do
    check all(
            parts <- list_of(SecretSamples.embedded_any(), min_length: 1, max_length: 4),
            max_runs: 100
          ) do
      text = Enum.map_join(parts, " ", &elem(&1, 0))
      once = Redact.string(ctx(), text)

      assert Redact.string(ctx(), once) == once
      assert Redact.detect(ctx(), once) == []
    end
  end

  property "safe text passes through unchanged" do
    check all(text <- SecretSamples.safe_text(), max_runs: 100) do
      assert Redact.string(ctx(), text) == text
    end
  end

  describe "negative controls" do
    for {name, value} <- @negative_controls do
      test "#{name} passes through unchanged" do
        value = unquote(value)
        assert Redact.string(ctx(), value) == value
        assert Redact.detect(ctx(), value) == []
      end
    end

    test "the operator golden Markdown passes through unchanged" do
      golden = File.read!(@golden_path)

      assert Redact.string(ctx(), golden) == golden
      assert Redact.detect(ctx(), golden) == []
    end
  end

  describe "rule details" do
    test "an assignment keeps its key and loses only the value" do
      assert Redact.string(ctx(), "pass" <> "word=hunter2x tail") ==
               "password=[redacted:secret] tail"
    end

    test "a bearer value is marked once and the authorization scheme word stays" do
      text = "Authorization: Bea" <> "rer abc12345def"
      out = Redact.string(ctx(), text)

      assert out == "Authorization: Bearer [redacted:token]"
      assert Redact.string(ctx(), out) == out
      assert Redact.string(ctx(), "Bea" <> "rer abc12345def") == "Bearer [redacted:token]"
    end

    test "an encrypted PEM block loses its headers and body" do
      text =
        "before -----BEGIN " <>
          "RSA PRIVATE KEY-----\nProc-Type: 4,ENCRYPTED\nDEK-Info: AES-128-CBC,0F1E\n\n" <>
          "qzbodyline\n-----END RSA PRIVATE KEY----- after"

      assert Redact.string(ctx(), text) == "before [redacted:secret] after"
    end

    test "an unterminated PEM block is removed up to the next markup boundary" do
      text = "a -----BEGIN " <> "PRIVATE KEY-----\nProc-Type: 4\nqzbody\" tail"
      assert Redact.string(ctx(), text) == "a [redacted:secret]\" tail"
    end

    test "real home, user and root paths are still removed" do
      for path <- ["/" <> "home/qzuser/x", "/" <> "Users/qzname", "/" <> "root/.ssh/id"] do
        assert Redact.string(ctx(), "see " <> path) == "see [redacted:path]"
      end

      assert Redact.string(ctx(), "/" <> "sys/settings") == "[redacted:path]"
    end

    test "a token inside an assignment is marked once and stays stable" do
      text = "pass" <> "word=gh" <> "p_" <> String.duplicate("a1", 18)
      out = Redact.string(ctx(), text)

      assert out == "password=[redacted:token]"
      assert Redact.string(ctx(), out) == out
    end

    test "octets above 255 and loopback are not addresses" do
      assert Redact.string(ctx(), "300.1.1.1 and 10.0.0.1") == "300.1.1.1 and [redacted:secret]"
    end

    test "a longer dotted number is not an address" do
      assert Redact.string(ctx(), "1.2.3.4.5") == "1.2.3.4.5"
    end

    test "userinfo is replaced and the host stays" do
      out = Redact.string(ctx(), "https" <> "://u:p@example.test/a")
      assert out == "https://[redacted:url-credentials]@example.test/a"
    end

    test "the marker introduces no angle bracket for any rule" do
      refute Enum.any?(SecretSamples.rules(), fn rule ->
               String.contains?("[redacted:#{rule}]", "<")
             end)
    end
  end

  describe "credential shapes" do
    for {name, input, expected} <- @credentials do
      test "#{name} is redacted by Layer A and refused by Layer B" do
        input = unquote(input)

        assert Redact.string(ctx(), input) == unquote(expected)
        assert {:error, :secret} = Redact.verify(ctx(), [input])
      end
    end
  end

  describe "adversarial input" do
    for prefix <- @adversarial_prefixes do
      test "128 KB of #{inspect(prefix)} stays within the counted-work budget" do
        prefix = unquote(prefix)

        input =
          prefix
          |> String.duplicate(div(131_072, byte_size(prefix)) + 1)
          |> binary_part(0, 131_072)

        ctx = ctx()

        Work.assert_work_within(
          fn -> Redact.string(ctx, input) end,
          @redaction_work_budget_reductions
        )

        Work.assert_work_within(
          fn -> Redact.detect(ctx, input) end,
          @redaction_work_budget_reductions
        )
      end
    end

    test "control: a stand-in spending more than the budget is rejected" do
      assert_raise ExUnit.AssertionError, ~r/over the budget/, fn ->
        Work.assert_work_within(
          fn -> Work.burn(@redaction_work_budget_reductions + 1_000_000) end,
          @redaction_work_budget_reductions
        )
      end
    end

    test "control: a linear stand-in under the budget is accepted" do
      spent =
        Work.assert_work_within(fn -> Work.burn(1_000_000) end, @redaction_work_budget_reductions)

      assert spent > 0
    end

    test "control: a function doing no work is rejected below the floor" do
      assert_raise ExUnit.AssertionError, ~r/under the floor/, fn ->
        Work.assert_work_within(fn -> :ok end, @redaction_work_budget_reductions)
      end
    end

    test "control: the real redactor on its worst input is rejected under a tiny budget" do
      input = String.duplicate("-----BEGIN A -----<", 131_072) |> binary_part(0, 131_072)
      ctx = ctx()

      assert_raise ExUnit.AssertionError, ~r/over the budget/, fn ->
        Work.assert_work_within(fn -> Redact.string(ctx, input) end, 1_000_000)
      end
    end
  end

  @carriers [
    {:text_node, "a text node escapes the built-in rules"},
    {:attribute, "an attribute value escapes the built-in rules"},
    {:citation, "a citation map escapes the built-in rules"},
    {:contract, "nested Contract text escapes the built-in rules"},
    {:situation, "a situation string escapes the built-in rules"},
    {:detail, "an error detail escapes the built-in rules"}
  ]

  defp carry(:text_node, ctx, text) do
    {:ok, out} =
      Markup.sanitize("<p>" <> Entities.escape(text, :text) <> "</p>",
        transform: Redact.transform(ctx)
      )

    out
  end

  defp carry(:attribute, ctx, text) do
    {:ok, out} =
      Markup.sanitize(~s(<p title=") <> Entities.escape(text, :attr) <> ~s(">x</p>),
        transform: Redact.transform(ctx)
      )

    out
  end

  defp carry(:citation, ctx, text) do
    {:ok, out} =
      Redact.data(ctx, %{"claim" => text, "path" => "records.json"}, :citation, ["citations", 0])

    inspect(out, limit: :infinity, printable_limit: :infinity)
  end

  defp carry(:contract, ctx, text) do
    {:ok, out} =
      Redact.data(
        ctx,
        %{"declaration" => %{"attrs" => [%{"doc" => text}], "doc" => text}},
        :contract,
        [
          "contract"
        ]
      )

    inspect(out, limit: :infinity, printable_limit: :infinity)
  end

  defp carry(:situation, ctx, text) do
    {:ok, out} = Redact.data(ctx, %{"text" => text, "authored" => true}, :text, ["situation"])
    inspect(out, limit: :infinity, printable_limit: :infinity)
  end

  defp carry(:detail, ctx, text) do
    error =
      Error.new(:render_failed, "failed: " <> text, %{reason: :x, nested: %{"detail" => text}})

    inspect(Redact.error(ctx, error), limit: :infinity, printable_limit: :infinity)
  end

  for {carrier, mutant} <- @carriers do
    property "carrier #{carrier}: #{mutant}" do
      carrier = unquote(carrier)

      check all({text, secret} <- SecretSamples.embedded_any(), max_runs: 100) do
        out = carry(carrier, ctx(), text)

        refute out =~ secret
        refute Entities.decode(out) =~ secret
      end
    end
  end

  for carrier <- [:text_node, :attribute] do
    property "carrier #{carrier}: a secret spelled with numeric references is still removed" do
      carrier = unquote(carrier)

      check all({text, secret} <- SecretSamples.embedded_any(), max_runs: 100) do
        out = carry(carrier, ctx(), SecretSamples.numeric_reference(text))

        refute out =~ secret
        refute Entities.decode(out) =~ secret
      end
    end
  end

  defp encode(:numeric, text), do: SecretSamples.numeric_reference(text)

  defp encode(:named, text),
    do: text |> Entities.escape(:attr) |> SecretSamples.named_reference()

  defp carry_raw(:text_node, ctx, raw) do
    {:ok, out} = Markup.sanitize("<p>" <> raw <> "</p>", transform: Redact.transform(ctx))
    out
  end

  defp carry_raw(:attribute, ctx, raw) do
    {:ok, out} =
      Markup.sanitize(~s(<p title=") <> raw <> ~s(">x</p>), transform: Redact.transform(ctx))

    out
  end

  for carrier <- [:text_node, :attribute],
      encoding <- [:numeric, :named] do
    property "carrier #{carrier}: a secret spelled with #{encoding} references is removed" do
      carrier = unquote(carrier)
      encoding = unquote(encoding)

      check all({text, secret} <- SecretSamples.embedded_any(), max_runs: 100) do
        out = carry_raw(carrier, ctx(), encode(encoding, text))

        refute out =~ secret
        refute Entities.decode(out) =~ secret
        assert Redact.verify(ctx(), [out]) == :ok
      end
    end
  end

  describe "data walker" do
    test "non-string values are left alone and non-string keys are not redacted" do
      term = %{
        "n" => 1,
        "ok" => true,
        "none" => nil,
        "atom" => :x,
        5 => "/" <> "tmp/a",
        :k => [2.5]
      }

      assert {:ok, out} = Redact.data(ctx(), term, :contract, [])
      assert out == %{term | 5 => "[redacted:path]"}
    end

    test "map keys pass through the built-ins and never the hook" do
      ctx = Redact.new(hook: {__MODULE__.Hooks, :notify})

      assert {:ok, %{"[redacted:path]" => "v"}} =
               Redact.data(ctx, %{("/" <> "tmp/a") => "v"}, :citation, [])

      assert_received {:hook, "v", %{kind: :citation, key: ["[redacted:path]"]}}
    end

    test "two keys that redact to the same key fail the walk" do
      term = %{("/" <> "tmp/a") => 1, ("/" <> "tmp/b") => 2}

      assert {:error, %Error{type: :invalid_scenario, details: %{stage: :redact}}} =
               Redact.data(ctx(), term, :detail, [])
    end

    test "the hook sees the carrier kind and the key path of each leaf" do
      ctx = Redact.new(hook: {__MODULE__.Hooks, :notify})

      assert {:ok, _} = Redact.data(ctx, %{"a" => %{"b" => ["x", "y"]}}, :contract, ["root"])

      assert_received {:hook, "x", %{kind: :contract, key: ["root", "a", "b"]}}
      assert_received {:hook, "y", %{kind: :contract, key: ["root", "a", "b"]}}
    end

    test "error redaction keeps closed fields and scrubs message and detail strings" do
      error =
        Error.new(:render_failed, "at " <> "/" <> "tmp/a", %{reason: :x, list: ["/" <> "tmp/b"]})

      assert %Error{
               type: :render_failed,
               message: "at [redacted:path]",
               details: %{reason: :x, list: ["[redacted:path]"]}
             } = Redact.error(ctx(), error)
    end

    test "error redaction passes the message and every detail string through the hook" do
      ctx = Redact.new(hook: {__MODULE__.Hooks, :customer})
      error = Error.new(:render_failed, "for O'Brien", %{reason: :x, who: ["O'Brien"]})

      assert %Error{
               type: :render_failed,
               message: "for [redacted:custom]",
               details: %{reason: :x, who: ["[redacted:custom]"]}
             } = Redact.error(ctx, error)
    end

    test "the hook sees the detail kind and key of each error string" do
      ctx = Redact.new(hook: {__MODULE__.Hooks, :describe})

      assert %Error{message: "m {:detail, :message}", details: %{"a" => [~s(d {:detail, ["a"]})]}} =
               Redact.error(ctx, Error.new(:render_failed, "m", %{"a" => ["d"]}))
    end

    test "a hook that fails on an error withholds the message" do
      ctx = Redact.new(hook: {__MODULE__.Hooks, :crash})
      error = Error.new(:render_failed, "for qzsecretname", %{who: "qzsecretname"})

      assert %Error{type: :render_failed, message: message, details: %{stage: :redact}} =
               Redact.error(ctx, error)

      assert message == "Error details were withheld because redaction failed"
    end

    test "a hook failure error passes through without running the hook again" do
      ctx = Redact.new(hook: {__MODULE__.Hooks, :crash})

      {:error, failure} = Redact.leaf(ctx, "x", %{kind: :text, key: :text_node})

      assert Redact.error(ctx, failure) == failure
    end

    test "a hook that hangs on an error is bounded by the context timeout" do
      ctx = Redact.new(hook: {__MODULE__.Hooks, :sleepy}, timeout: 50)

      assert %Error{type: :invalid_scenario, details: %{stage: :redact_hook}} =
               Redact.error(ctx, Error.new(:render_failed, "m"))
    end
  end

  describe "transform" do
    test "the hook receives text that the built-ins already redacted" do
      ctx = Redact.new(hook: {__MODULE__.Hooks, :notify})
      secret = "pass" <> "word=hunter2x"

      assert {:ok, "<p>password=[redacted:secret]</p>"} =
               Markup.sanitize("<p>" <> secret <> "</p>", transform: Redact.transform(ctx))

      assert_received {:hook, "password=[redacted:secret]", %{kind: :text, key: :text_node}}
    end

    test "an attribute carries its name as the key" do
      ctx = Redact.new(hook: {__MODULE__.Hooks, :notify})

      assert {:ok, _} = Markup.sanitize(~s(<p title="t">x</p>), transform: Redact.transform(ctx))
      assert_received {:hook, "t", %{kind: :attr, key: "title"}}
    end

    test "an entity-hidden path is removed and the remainder re-escaped" do
      hidden = SecretSamples.numeric_reference("/" <> "tmp/" <> "qzhidden" <> " & <ok>")

      assert {:ok, out} =
               Markup.sanitize("<p>" <> hidden <> "</p>", transform: Redact.transform(ctx()))

      assert out == "<p>[redacted:path] &amp; &lt;ok&gt;</p>"
    end

    test "a text node that only uses harmless entities keeps its bytes" do
      assert {:ok, "<p>a &amp; b</p>"} =
               Markup.sanitize("<p>a &amp; b</p>", transform: Redact.transform(ctx()))
    end

    test "named punctuation references are decoded before the rules run" do
      for {raw, expected} <- [
            {"pass" <> "word&equals;hunter2x", "password=[redacted:secret]"},
            {"10&period;0&period;0&period;5", "[redacted:secret]"},
            {"c:&bsol;Users&bsol;qzname", "[redacted:path]"},
            {"sk&lowbar;live&lowbar;" <> String.duplicate("a1", 12), "[redacted:token]"}
          ] do
        assert {:ok, "<p>" <> ^expected <> "</p>"} =
                 Markup.sanitize("<p>" <> raw <> "</p>", transform: Redact.transform(ctx()))
      end
    end

    test "an unknown named reference fails closed in text and attributes" do
      for markup <- ["<p>pass&unknownref;word</p>", ~s(<p title="a&zzz;b">x</p>)] do
        assert {:error, %Error{type: :render_failed, details: %{reason: :unknown_entity}}} =
                 Markup.sanitize(markup, transform: Redact.transform(ctx()))
      end
    end

    test "a redacted node re-escapes only what it decoded" do
      raw = "&amp;bsol; &copy; and pass" <> "word=hunter2x"

      assert {:ok, out} =
               Markup.sanitize("<p>" <> raw <> "</p>", transform: Redact.transform(ctx()))

      assert out == "<p>&amp;bsol; \u00A9 and password=[redacted:secret]</p>"
    end

    test "the hook receives decoded text and its replacement is escaped" do
      ctx = Redact.new(hook: {__MODULE__.Hooks, :customer})

      assert {:ok, out} =
               Markup.sanitize(~s(<p title="O&#39;Brien">Dear O&#39;Brien &amp; AT&amp;T</p>),
                 transform: Redact.transform(ctx)
               )

      assert out == ~s(<p title="[redacted:custom]">Dear [redacted:custom] &amp; AT&amp;T</p>)
    end

    test "an unchanged value keeps its original encoding" do
      ctx = Redact.new(hook: {__MODULE__.Hooks, :notify})

      assert {:ok, ~s(<p title="O&#39;Brien">O&#39;Brien</p>)} =
               Markup.sanitize(~s(<p title="O&#39;Brien">O&#39;Brien</p>),
                 transform: Redact.transform(ctx)
               )

      assert_received {:hook, "O'Brien", %{kind: :text, key: :text_node}}
      assert_received {:hook, "O'Brien", %{kind: :attr, key: "title"}}
    end

    test "route hrefs and sources keep OS-root segments while text and other attributes do not" do
      markup =
        ~s(<a href="/sys/settings" title="/sys/settings">/sys/settings</a>) <>
          ~s(<a href="/home">x</a><img src="/lib/logo.png" alt="logo"/>)

      assert {:ok, out} = Markup.sanitize(markup, transform: Redact.transform(ctx()))

      assert out ==
               ~s(<a href="/sys/settings" title="[redacted:path]">[redacted:path]</a>) <>
                 ~s(<a href="/home">x</a><img src="/lib/logo.png" alt="logo"/>)

      assert :ok = Redact.verify(ctx(), [out])
    end

    test "a cwd literal is still removed from a route href" do
      href = SecretSamples.cwd() <> "/lib/x.ex"

      assert {:ok, ~s(<a href="[redacted:path]/lib/x.ex">x</a>)} =
               Markup.sanitize(~s(<a href=") <> href <> ~s(">x</a>),
                 transform: Redact.transform(ctx())
               )
    end

    test "a sensitive form field loses its value" do
      for {name, marker} <- [
            {"_csrf_token", "[redacted:token]"},
            {"api_Token", "[redacted:token]"},
            {"_csrf&lowbar;token", "[redacted:token]"},
            {"user[Password]", "[redacted:secret]"},
            {"client_secret", "[redacted:secret]"},
            {"passwd", "[redacted:secret]"}
          ] do
        markup = ~s(<input type="hidden" name=") <> name <> ~s(" value="qzfieldvalue">)

        assert {:ok, out} = Markup.sanitize(markup, transform: Redact.transform(ctx()))

        assert out ==
                 ~s(<input type="hidden" name=") <> name <> ~s(" value=") <> marker <> ~s(">)
      end
    end

    test "an ordinary form field keeps its value and the hook sees the marker" do
      ctx = Redact.new(hook: {__MODULE__.Hooks, :notify})

      assert {:ok, ~s(<input name="email" value="qzvalue" placeholder="qzvalue">)} =
               Markup.sanitize(~s(<input name="email" value="qzvalue" placeholder="qzvalue">),
                 transform: Redact.transform(ctx)
               )

      assert {:ok, ~s(<input value="qzvalue">)} =
               Markup.sanitize(~s(<input value="qzvalue">), transform: Redact.transform(ctx))

      assert {:ok, ~s(<input name="token" placeholder="qzvalue" value="[redacted:token]">)} =
               Markup.sanitize(~s(<input name="token" placeholder="qzvalue" value="qzvalue">),
                 transform: Redact.transform(ctx)
               )

      assert_received {:hook, "[redacted:token]", %{kind: :attr, key: "value"}}
    end
  end

  @hook_failures [
    {"crash", {__MODULE__.Hooks, :crash}},
    {"throw", {__MODULE__.Hooks, :throw_value}},
    {"non-binary return", {__MODULE__.Hooks, :non_binary}},
    {"ok tuple with a non-binary", {__MODULE__.Hooks, :ok_integer}},
    {"undefined function", {__MODULE__.Hooks, :missing_function}},
    {"undefined module", {Fablebook.Bundle.RedactTest.NoSuchHookModule, :redact}}
  ]

  describe "hook" do
    for {name, hook} <- @hook_failures do
      test "#{name} fails closed with the hook stage and no input in the message" do
        ctx = Redact.new(hook: unquote(Macro.escape(hook)))
        input = "visible " <> "qzinput"

        assert {:error, %Error{type: :invalid_scenario, message: message, details: details}} =
                 Redact.leaf(ctx, input, %{kind: :text, key: :text_node})

        assert details == %{stage: :redact_hook}
        refute message =~ "qzinput"
      end
    end

    test "a hook that sleeps past the timeout fails closed" do
      ctx = Redact.new(hook: {__MODULE__.Hooks, :sleepy})

      assert {:error, %Error{type: :invalid_scenario, details: %{stage: :redact_hook}}} =
               Redact.guarded(
                 ctx,
                 fn -> Redact.leaf(ctx, "x", %{kind: :text, key: :text_node}) end,
                 50
               )
    end

    test "a crash outside the hook inside a guarded pass is a render failure" do
      ctx = Redact.new(hook: {__MODULE__.Hooks, :notify})

      assert {:error, %Error{type: :render_failed, message: "Bundle generation failed"}} =
               Redact.guarded(ctx, fn -> raise "boom" end, 500)
    end

    test "a guarded pass returns the function result when the hook behaves" do
      ctx = Redact.new(hook: {__MODULE__.Hooks, :notify})
      assert {:ok, "x"} = Redact.guarded(ctx, fn -> {:ok, "x"} end, 500)
    end

    test "without a hook the function runs directly in the calling process" do
      caller = self()
      assert ^caller = Redact.guarded(Redact.new(), fn -> self() end, 50)
    end

    test "an ok tuple with a binary is accepted" do
      ctx = Redact.new(hook: {__MODULE__.Hooks, :ok_binary})
      assert {:ok, "ok:x"} = Redact.leaf(ctx, "x", %{kind: :text, key: :text_node})
    end

    test "a hook cannot undo a built-in redaction" do
      ctx = Redact.new(hook: {__MODULE__.Hooks, :unredact})
      assert {:ok, out} = Redact.leaf(ctx, "fine", %{kind: :text, key: :text_node})

      assert out == "Bearer [redacted:token]"
    end

    test "a hook can add the custom marker and it survives" do
      ctx = Redact.new(hook: {__MODULE__.Hooks, :append_custom})
      assert {:ok, "x [redacted:custom]"} = Redact.leaf(ctx, "x", %{kind: :text, key: :text_node})
      assert Redact.detect(ctx, "x [redacted:custom]") == []
    end

    test "an invalid hook declaration is rejected when the context is built" do
      assert_raise ArgumentError, fn -> Redact.new(hook: "not a hook") end
    end
  end

  describe "layer B" do
    test "reports the first rule in a Markdown artifact" do
      bytes = "# Title\n\nsee " <> "/" <> "tmp/a\n"
      assert {:error, :path} = Redact.verify_artifact(ctx(), "BUNDLE.md", bytes)
    end

    test "reports a rule hidden behind numeric references" do
      bytes = SecretSamples.numeric_reference("/" <> "tmp/a")
      assert {:error, :path} = Redact.verify_artifact(ctx(), "BUNDLE.md", bytes)
    end

    test "reports a rule hidden behind zero-padded numeric references" do
      for bytes <- [
            "<p>password&#0000000061;hunter2hunter2</p>",
            "<p>password&#x00000003d;hunter2hunter2</p>"
          ] do
        assert {:error, :secret} = Redact.verify_artifact(ctx(), "BUNDLE.md", bytes)
      end
    end

    test "refuses references a browser decodes that the decoder does not" do
      for bytes <- ["<p>password&quot=hunter2hunter2</p>", "<p>price&#128;12345</p>"] do
        assert {:error, :entity} = Redact.verify_artifact(ctx(), "BUNDLE.md", bytes)
      end
    end

    test "refuses a numeric reference it cannot decode" do
      assert {:error, :entity} = Redact.verify_artifact(ctx(), "BUNDLE.md", "x&#12345678901;y")
    end

    test "reports a hit in a decoded JSON string value" do
      json = IO.iodata_to_binary(:json.encode(%{"a" => ["ok", %{"b" => "/" <> "tmp/a"}]}))
      assert {:error, :path} = Redact.verify_artifact(ctx(), "bundle.json", json)
    end

    test "reports a hit in a decoded JSON key" do
      json = IO.iodata_to_binary(:json.encode(%{("/" <> "tmp/a") => 1}))
      assert {:error, :path} = Redact.verify_artifact(ctx(), "bundle.json", json)
    end

    test "reports a hit hidden by JSON string escapes" do
      json = ~S({"a": "\u002f) <> "tmp/a" <> ~S("})
      assert {:error, :path} = Redact.verify_artifact(ctx(), "bundle.json", json)
    end

    test "a clean artifact verifies and the golden Markdown is clean" do
      json = IO.iodata_to_binary(:json.encode(%{"a" => [1, nil, true, "fine"]}))

      assert :ok = Redact.verify_artifact(ctx(), "bundle.json", json)
      assert :ok = Redact.verify_artifact(ctx(), "BUNDLE.md", File.read!(@golden_path))
    end

    test "invalid JSON is reported, never accepted" do
      assert {:error, :invalid_json} = Redact.verify_artifact(ctx(), "bundle.json", "{")
    end

    test "verify checks the raw and the decoded form of each string" do
      assert :ok = Redact.verify(ctx(), ["fine", "also fine"])
      assert {:error, :secret} = Redact.verify(ctx(), ["fine", "pass" <> "word=hunter2x"])
    end

    test "secrets hidden behind named references are refused" do
      assert {:error, :secret} = Redact.verify(ctx(), ["pass" <> "word&equals;hunter2hunter2"])
      assert {:error, :secret} = Redact.verify(ctx(), ["10&period;0&period;0&period;5"])
      assert {:error, :path} = Redact.verify(ctx(), ["c:&bsol;Users&bsol;qzname"])

      assert {:error, :token} =
               Redact.verify(ctx(), ["sk&lowbar;live&lowbar;" <> String.duplicate("a1", 12)])
    end

    test "an undecodable named reference fails closed" do
      assert {:error, :entity} = Redact.verify(ctx(), ["pass&unknownref;word"])
      assert {:error, :entity} = Redact.verify_artifact(ctx(), "BUNDLE.md", "a &zzz; b")
      assert :ok = Redact.verify(ctx(), ["a &amp; b &mdash; c AT&amp;T; &#47;x"])
    end

    test "a rule hit wins over an undecodable reference" do
      assert {:error, :path} = Redact.verify(ctx(), ["&zzz; /" <> "tmp/a"])
    end

    test "rewrites nothing: the input binary is the same value afterwards" do
      bytes = "see " <> "/" <> "tmp/a"
      copy = :binary.copy(bytes)

      assert {:error, :path} = Redact.verify_artifact(ctx(), "BUNDLE.md", bytes)
      assert bytes == copy
    end
  end

  defmodule Hooks do
    @moduledoc false

    alias Fablebook.Bundle.Redact

    def notify(value, meta) do
      send(self(), {:hook, value, meta})
      value
    end

    def crash(_value, _meta), do: raise("hook crashed")
    def throw_value(_value, _meta), do: throw(:hook_threw)
    def non_binary(_value, _meta), do: 42
    def ok_integer(_value, _meta), do: {:ok, 1}
    def ok_binary(value, _meta), do: {:ok, "ok:" <> value}

    def sleepy(value, _meta) do
      Process.sleep(2_000)
      value
    end

    def unredact(_value, _meta), do: "Bea" <> "rer abc12345def"

    def describe(value, %{kind: kind, key: key}), do: value <> " " <> inspect({kind, key})

    def customer(value, meta) do
      send(self(), {:hook, value, meta})
      String.replace(value, "O'Brien", Redact.custom_marker())
    end

    def append_custom(value, _meta), do: value <> " " <> Redact.custom_marker()
  end
end
