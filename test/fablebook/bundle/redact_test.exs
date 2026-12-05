defmodule Fablebook.Bundle.RedactTest do
  use ExUnit.Case, async: true
  use ExUnitProperties

  alias Fablebook.Bundle.Redact
  alias Fablebook.Test.SecretSamples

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
    {"marker", "[redacted:path]"}
  ]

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
      text = parts |> Enum.map(&elem(&1, 0)) |> Enum.join(" ")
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

    test "a bearer value is marked before the authorization assignment sees it" do
      text = "Authorization: Bea" <> "rer abc12345def"
      out = Redact.string(ctx(), text)

      assert out == "Authorization: [redacted:secret] [redacted:token]"
      assert Redact.string(ctx(), "Bea" <> "rer abc12345def") == "Bearer [redacted:token]"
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

  describe "adversarial input" do
    for prefix <- @adversarial_prefixes do
      test "128 KB of #{inspect(prefix)} finishes in bounded time" do
        prefix = unquote(prefix)

        input =
          prefix
          |> String.duplicate(div(131_072, byte_size(prefix)) + 1)
          |> binary_part(0, 131_072)

        {micros, _out} = :timer.tc(fn -> Redact.string(ctx(), input) end)
        {detect_micros, _hits} = :timer.tc(fn -> Redact.detect(ctx(), input) end)

        assert micros < 3_000_000
        assert detect_micros < 3_000_000
      end
    end
  end
end
