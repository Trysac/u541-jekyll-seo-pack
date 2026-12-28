# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::JekyllSeoPack::Support do
  let(:config) { { "url" => "https://example.com", "baseurl" => "/blog" } }

  it "escapes HTML" do
    expect(described_class.escape_html(%(Tom & "Ana" <3))).to eq("Tom &amp; &quot;Ana&quot; &lt;3")
  end

  it "unescapes HTML" do
    expect(described_class.unescape_html("a&nbsp;&lt;b&gt;&amp;lt;")).to eq("a <b>&lt;")
  end

  it "strips tags and collapses whitespace" do
    expect(described_class.plain_text("<p>Hello\n  <b>big</b> &amp; world</p>")).to eq("Hello big & world")
  end

  it "rejects a text above the size limit with a typed error" do
    expect { described_class.plain_text("a" * 1_000_001) }
      .to raise_error(Trysac::JekyllSeoPack::Error) { |error| expect(error.code).to eq("text_too_large") }
  end

  it "truncates on word boundaries" do
    text = "#{"word " * 49}word"
    expect(described_class.truncate(text)).to eq("#{"word " * 31}word")
    expect(described_class.truncate("aaaa bbbb", 4)).to eq("aaaa")
  end

  it "keeps short texts and cuts long single words" do
    expect(described_class.truncate("x" * 200)).to eq("x" * 160)
    expect(described_class.truncate("short")).to eq("short")
  end

  it "prefers the front matter description" do
    expect(described_class.description("  Own\ntext ", "<p>Excerpt</p>")).to eq("Own text")
  end

  it "falls back to the excerpt" do
    expect(described_class.description(nil, "<p>Excerpt</p>")).to eq("Excerpt")
    expect(described_class.description(nil, "<p> </p>")).to be_nil
    expect(described_class.description("", nil)).to be_nil
  end

  it "joins url, baseurl and path without index.html" do
    expect(described_class.absolute_url(config, "/hello/")).to eq("https://example.com/blog/hello/")
    expect(described_class.absolute_url(config, "/hello/index.html")).to eq("https://example.com/blog/hello/")
    expect(described_class.absolute_url(config, "index.html")).to eq("https://example.com/blog/")
  end

  it "joins url, baseurl and path without double slashes" do
    messy = { "url" => "https://example.com/", "baseurl" => "/blog/" }
    expect(described_class.absolute_url(config, nil)).to eq("https://example.com/blog/")
    expect(described_class.absolute_url(config, "/feed.xml")).to eq("https://example.com/blog/feed.xml")
    expect(described_class.absolute_url(messy, "//a//b/")).to eq("https://example.com/blog/a/b/")
  end

  it "formats dates and blank values" do
    expect(described_class.date_string(Time.utc(2024, 1, 2))).to eq("2024-01-02")
    expect(described_class.date_string(" 2024-05-06 ")).to eq("2024-05-06")
    expect(described_class.date_string(nil)).to be_nil
  end

  it "gives nil for a blank value" do
    expect(described_class.presence("  ")).to be_nil
  end

  it "writes JSON that cannot close a script element" do
    json = described_class.json_ld("name" => "</script> & \u2028")
    expect(json).not_to include("<", ">", "&", "\u2028")
    expect(JSON.parse(json)["name"]).to eq("</script> & \u2028")
  end

  it "reads strict mode from the configuration" do
    expect(described_class.strict?("seo_pack" => { "strict" => true })).to be(true)
    expect(described_class.strict?("seo_pack" => { "strict" => false })).to be(false)
  end

  it "is not strict for other configurations" do
    expect(described_class.strict?("seo_pack" => "yes")).to be(false)
    expect(described_class.strict?({})).to be(false)
  end

  it "keeps the stable error code and a short message" do
    error = Trysac::JekyllSeoPack::Error.new("x" * 500)
    expect(error.message.length).to eq(200)
    expect(error.code).to eq("seo_pack_error")
  end
end
