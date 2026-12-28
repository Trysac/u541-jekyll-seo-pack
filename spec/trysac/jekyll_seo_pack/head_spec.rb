# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::JekyllSeoPack::Head do
  let(:config) { { "url" => "https://example.com", "baseurl" => "", "title" => "My Blog" } }

  def ld(html)
    JSON.parse(html[%r{<script type="application/ld\+json">(.*?)</script>}m, 1])
  end

  it "writes title, description, canonical, Open Graph and structured data" do
    page = { "title" => "Hello", "url" => "/hello/", "description" => "Hi", "image" => { "path" => "/a.png" } }
    html = described_class.new(config, page).html
    expect(html).to include("<title>Hello | My Blog</title>",
                            %(<meta name="description" content="Hi">),
                            %(<link rel="canonical" href="https://example.com/hello/">),
                            %(<meta property="og:url" content="https://example.com/hello/">),
                            %(<meta property="og:image" content="https://example.com/a.png">),
                            %(<meta property="og:site_name" content="My Blog">))
    expect(ld(html)).to include("@type" => "WebPage", "name" => "Hello")
  end

  it "keeps an absolute image address and writes no image when there is none" do
    page = { "url" => "/", "image" => "https://cdn.example.com/x.png" }
    expect(described_class.new(config, page).html).to include("https://cdn.example.com/x.png")
    expect(described_class.new(config, { "url" => "/" }).html).not_to include("og:image")
  end

  it "writes the robots element for noindex pages only" do
    expect(described_class.new(config,
                               { "noindex" => true }).html).to include(%(<meta name="robots" content="noindex">))
    expect(described_class.new(config, { "noindex" => false }).html).not_to include("robots")
  end

  it "writes no title element without any title" do
    html = described_class.new({ "url" => "https://example.com" }, { "url" => "/" }).html
    expect(html).not_to include("<title>", "og:title", "og:site_name")
    expect(ld(html)).not_to have_key("name")
  end

  it "does not repeat a title equal to the site title" do
    expect(described_class.new(config, { "title" => "My Blog" }).html).to include("<title>My Blog</title>")
  end

  it "gives BlogPosting with headline, datePublished and author for posts" do
    page = { "collection" => "posts", "title" => "T", "date" => Time.utc(2024, 3, 5), "lastmod" => "2024-04-01" }
    data = ld(described_class.new(config.merge("author" => { "name" => "Ann" }), page).html)
    expect(data).to include("@type" => "BlogPosting", "headline" => "T", "datePublished" => "2024-03-05T00:00:00Z",
                            "dateModified" => "2024-04-01", "author" => { "@type" => "Person", "name" => "Ann" })
  end

  it "omits the author and dates of a post when unknown" do
    data = ld(described_class.new(config, { "collection" => "posts", "title" => "T" }).html)
    expect(data).not_to have_key("author")
    expect(data).not_to have_key("datePublished")
  end

  it "keeps the host of a protocol-relative image and takes the scheme of the site" do
    page = { "url" => "/", "image" => "//cdn.example.com/x.png" }
    { "http://example.com" => "http", "https://example.com" => "https", nil => "https" }.each do |url, scheme|
      html = described_class.new({ "url" => url }, page).html
      expect(html).to include(%(<meta property="og:image" content="#{scheme}://cdn.example.com/x.png">))
    end
  end
end
