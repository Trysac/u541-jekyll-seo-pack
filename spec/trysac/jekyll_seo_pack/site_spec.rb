# frozen_string_literal: true

require "spec_helper"
require "json"
require "tmpdir"
require_relative "../../support/fixture_site"

RSpec.describe "Trysac::JekyllSeoPack on a fixture site" do
  let(:root) { Dir.mktmpdir("seo-pack") }

  after { FileUtils.remove_entry(root) }

  def page(front, body = "Body text.")
    "---\n#{front}\n---\n#{body}\n"
  end

  def build(files, config = {}, name = "_site")
    FixtureSite.build(root, files, config, name: name)
  end

  def read(path, name: "_site")
    File.read(File.join(root, name, path))
  end

  def ld(html)
    JSON.parse(html[%r{<script type="application/ld\+json">(.*?)</script>}m, 1])
  end

  it "writes the title with the site name" do
    build("index.md" => page("title: Hello\ndescription: Greeting"))
    expect(read("index.html")).to include("<title>Hello | My Blog</title>")
  end

  it "joins url, baseurl and path in the canonical link" do
    build("hello/index.md" => page("title: Hello\ndescription: d"))
    html = read("hello/index.html")
    expect(html).to include(%(<link rel="canonical" href="https://example.com/blog/hello/">))
    expect(html).not_to include("blog//")
    expect(html).not_to match(/href="[^"]*index\.html/)
  end

  it "uses the front matter description" do
    build("index.md" => page("title: T\ndescription: From front matter"))
    expect(read("index.html")).to include(%(<meta name="description" content="From front matter">))
  end

  it "builds the description from the excerpt, cut on a full word at 160 characters" do
    body = (0..59).map { |i| "word#{i}" }.join(" ")
    build("_posts/2024-03-05-post.md" => page("title: P", body))
    description = read("post/index.html")[/name="description" content="([^"]*)"/, 1]
    expect(description.length).to be <= 160
    expect(body).to start_with("#{description} ")
    expect(description).not_to include("<")
  end

  it "escapes a title in HTML and keeps it valid in JSON-LD" do
    title = %(Tom & "Ana" <3)
    build("index.md" => page(%(title: 'Tom & "Ana" <3'\ndescription: d)))
    html = read("index.html")
    expect(html).to include("<title>Tom &amp; &quot;Ana&quot; &lt;3 | My Blog</title>")
    expect(ld(html)["name"]).to eq(title)
  end

  it "cannot be closed early by </script> in a title" do
    title = "</script><b>x"
    build("index.md" => page(%(title: "</script><b>x"\ndescription: d)))
    html = read("index.html")
    expect(html.scan(/<script\b/i).size).to eq(1)
    expect(html.scan(%r{</script}i).size).to eq(1)
    expect(ld(html)["name"]).to eq(title)
  end

  it "gives BlogPosting for posts and WebPage for pages" do
    build("_posts/2024-03-05-post.md" => page("title: Hello\ndescription: d\nauthor: Bob"),
          "about/index.md" => page("title: About\ndescription: d"))
    post = ld(read("post/index.html"))
    expect(post).to include("@type" => "BlogPosting", "headline" => "Hello",
                            "author" => { "@type" => "Person", "name" => "Bob" })
    expect(post["datePublished"]).to start_with("2024-03-05")
    expect(ld(read("about/index.html"))["@type"]).to eq("WebPage")
  end

  it "writes a sitemap in URL order and leaves out sitemap false and noindex pages" do
    build("d/index.md" => page("title: D\ndescription: d"),
          "_posts/2024-03-05-post.md" => page("title: P\ndescription: d"),
          "c/index.md" => page("title: C\ndescription: d\nnoindex: true"),
          "b/index.md" => page("title: B\ndescription: d\nsitemap: false"),
          "a/index.md" => page("title: A\ndescription: d\nlastmod: 2024-01-02"))
    xml = read("sitemap.xml")
    expect(xml.scan(%r{<loc>(.*?)</loc>}).flatten).to eq(
      %w[https://example.com/blog/a/ https://example.com/blog/d/ https://example.com/blog/post/]
    )
    expect(xml).to include("<loc>https://example.com/blog/a/</loc><lastmod>2024-01-02</lastmod>")
  end

  it "writes the robots element for noindex pages when {% seo_pack %} is in the layout" do
    build("c/index.md" => page("title: C\ndescription: d\nnoindex: true"))
    expect(read("c/index.html")).to include(%(<meta name="robots" content="noindex">))
  end

  it "builds with Jekyll::Site#process and strict false by default" do
    site = build("index.md" => page("title: T\ndescription: d"))
    expect(site.config["seo_pack"]).to be_nil
  end

  context "with the audit" do
    let(:logger) { instance_double(Jekyll::LogAdapter).as_null_object }
    let(:files) do
      { "a/index.md" => page("title: Hello\ndescription: d"), "b/index.md" => page("title: Hello\ndescription: d"),
        "c/index.md" => page("title: C") }
    end

    before { allow(Jekyll).to receive(:logger).and_return(logger) }

    it "prints the problems of a build" do
      build(files)
      expect(logger).to have_received(:warn).with("SeoPack:", 'duplicate title "Hello": /a/, /b/')
      expect(logger).to have_received(:warn).with("SeoPack:", "missing description: /c/")
    end

    it "fails the build with seo_pack: {strict: true}" do
      expect { build(files, "seo_pack" => { "strict" => true }) }
        .to raise_error(Trysac::JekyllSeoPack::Error) { |error| expect(error.code).to eq("strict_violation") }
    end
  end

  it "writes Open Graph elements with an absolute image only when there is an image" do
    build("index.md" => page("title: Hello\ndescription: d\nimage: /img/a.png"),
          "plain/index.md" => page("title: Plain\ndescription: d"))
    html = read("index.html")
    expect(html).to include(%(<meta property="og:title" content="Hello">),
                            %(<meta property="og:url" content="https://example.com/blog/">),
                            %(<meta property="og:image" content="https://example.com/blog/img/a.png">))
    expect(read("plain/index.html")).not_to include("og:image")
  end

  it "gives identical bytes for two builds" do
    files = { "index.md" => page("title: Home\ndescription: d"),
              "_posts/2024-03-05-post.md" => page("title: P\ndescription: d") }
    build(files, {}, "_one")
    build(files, {}, "_two")
    one = File.join(root, "_one")
    two = File.join(root, "_two")
    names = Dir.glob("**/*", base: one).select { |name| File.file?(File.join(one, name)) }.sort
    expect(names).to include("sitemap.xml", "index.html")
    expect(Dir.glob("**/*", base: two).select { |name| File.file?(File.join(two, name)) }.sort).to eq(names)
    names.each { |name| expect(File.binread(File.join(one, name))).to eq(File.binread(File.join(two, name))) }
  end
end
