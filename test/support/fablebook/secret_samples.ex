defmodule Fablebook.Test.SecretSamples do
  @moduledoc false

  import StreamData

  @words ~w(the shipment is failed driver route status note recovery console action review)
  @alnum Enum.concat([?a..?z, ?A..?Z, ?0..?9])
  @upper_alnum Enum.concat(?A..?Z, ?0..?9)
  @jwt_chars Enum.concat([@alnum, [?_, ?-]])
  @letters Enum.concat(?a..?z, ?A..?Z)
  @base64 Enum.concat([@alnum, [?+]])
  @named %{
    ?= => "&equals;",
    ?. => "&period;",
    ?_ => "&lowbar;",
    ?\\ => "&bsol;",
    ?/ => "&sol;",
    ?: => "&colon;"
  }

  @rules [:path, :env, :"url-credentials", :secret, :token]

  def rules, do: @rules

  def env do
    %{
      ("SERVICE_" <> "API_KEY") => "zk" <> "7vm3qp9xw2d",
      "USER" => "deploy" <> "bot4821",
      "LANG" => "en_US.UTF-8",
      ("SHORT_" <> "TOKEN") => "abc",
      "PATH" => "/usr" <> "/bin"
    }
  end

  def cwd, do: "/work/" <> "uniquespace"
  def build_path, do: "/ci/" <> "buildspace" <> "/_build"

  def sample(:path) do
    one_of([
      map(fragment(), &{"/" <> "Users" <> "/" <> &1 <> "/work/app.ex", &1}),
      map(fragment(), &{"/" <> "home" <> "/" <> &1 <> "/.config", &1}),
      map(fragment(), &{"/" <> "root" <> "/.ssh/" <> &1, &1}),
      map(fragment(), &{"/" <> "Users" <> "/" <> &1, &1}),
      map(fragment(), &{"file" <> ":///" <> "var/" <> &1 <> "/x", &1}),
      map(fragment(), &{"C:" <> "\\" <> "Users" <> "\\" <> &1 <> "\\app", &1}),
      map(fragment(), &{"\\\\" <> &1 <> "\\share\\x", &1}),
      map(member_of(["uniquespace", "buildspace"]), fn word ->
        {if(word == "uniquespace", do: cwd(), else: build_path()) <> "/lib/x.ex", word}
      end)
    ])
  end

  def sample(:env) do
    map(member_of(["zk" <> "7vm3qp9xw2d", "deploy" <> "bot4821"]), &{&1, &1})
  end

  def sample(:"url-credentials") do
    one_of([
      map(fragment(), &{"https" <> "://" <> "alice:" <> &1 <> "@example.test/x", &1}),
      map(fragment(), &{"https://example.test/cb?" <> "tok" <> "en=" <> &1, &1}),
      map(fragment(), &{"https://example.test/cb?a=1&" <> "client_" <> "secret=" <> &1, &1})
    ])
  end

  def sample(:secret) do
    one_of([
      map(fragment(), &{"pass" <> "word=" <> &1, &1}),
      map(fragment(), &{"api" <> "_key: " <> &1, &1}),
      map(fragment(), &{"\"cookie\": \"" <> &1 <> "\"", &1}),
      map(string(@base64, length: 18), &{"Authorization: Ba" <> "sic " <> &1 <> "==", &1}),
      map(string(@letters, length: 16), &{"Authorization: Bea" <> "rer " <> &1, &1}),
      map(fragment(), &{"SECRET_KEY" <> "_BASE=" <> &1, &1}),
      map(fragment(), &{"AWS_SECRET" <> "_ACCESS_KEY=" <> &1, &1}),
      map(fragment(), &{"aws_access" <> "_key: " <> &1, &1}),
      map(fragment(), &{"x-api" <> "-key: " <> &1, &1}),
      map(fragment(), &{"api" <> "-key=" <> &1, &1}),
      map(fragment(), &{"{\"access" <> "_token\":\"" <> &1 <> "\"}", &1}),
      map(fragment(), &{"refresh" <> "_token: " <> &1, &1}),
      map(fragment(), &{"id" <> "_token=" <> &1, &1}),
      map(fragment(), &{"tok" <> "en: " <> &1 <> "7", &1}),
      map(fragment(), fn body ->
        {"-----BEGIN " <>
           "RSA PRIVATE KEY-----\nProc-Type: 4,ENCRYPTED\n" <>
           "DEK-Info: AES-128-CBC,0F1E2D3C\n\n" <> body <> "\n-----END RSA PRIVATE KEY-----",
         body}
      end),
      map(fragment(), fn body ->
        {"-----BEGIN " <> "PRIVATE KEY-----\n" <> body <> "\n-----END PRIVATE KEY-----", body}
      end),
      map(integer(1..254), fn last ->
        address = Enum.join([203, 0, 113, last], ".")
        {address, address}
      end)
    ])
  end

  def sample(:token) do
    one_of([
      map(string(@upper_alnum, length: 16), &{"AK" <> "IA" <> &1, &1}),
      map(string(@alnum, length: 36), &{"gh" <> "p_" <> &1, &1}),
      map(
        {string(@jwt_chars, length: 12), string(@jwt_chars, length: 12),
         string(@jwt_chars, length: 12)},
        fn {a, b, c} -> {"ey" <> "J" <> a <> "." <> "ey" <> "J" <> b <> "." <> c, a} end
      ),
      map(string(@alnum, length: 12), &{"xo" <> "xb-" <> &1, &1}),
      map(string(@alnum, length: 24), &{"sk" <> "_live_" <> &1, &1}),
      map(string(@alnum, length: 35), &{"AI" <> "za" <> &1, &1}),
      map(string(@alnum, length: 36), &{"np" <> "m_" <> &1, &1}),
      map(string(@alnum, length: 14), &{"Bea" <> "rer " <> "a1" <> &1, "a1" <> &1}),
      map(fragment(), &{"_csrf" <> "_token=" <> &1, &1})
    ])
  end

  def embedded(rule) do
    bind({sample(rule), safe_words()}, fn {{text, secret}, words} ->
      map(integer(0..length(words)), fn at ->
        {before, rest} = Enum.split(words, at)
        {Enum.join(before ++ [text | rest], " "), secret}
      end)
    end)
  end

  def embedded_any, do: one_of(Enum.map(@rules, &embedded/1))

  def safe_words, do: list_of(member_of(@words), max_length: 10)

  def safe_text, do: map(safe_words(), &Enum.join(&1, " "))

  def numeric_reference(text) do
    for <<char <- text>>, into: "", do: "&#" <> Integer.to_string(char) <> ";"
  end

  def named_reference(text) do
    for <<char <- text>>, into: "", do: Map.get(@named, char, <<char>>)
  end

  defp fragment, do: map(string(@alnum, length: 12), &("qz" <> &1))
end
