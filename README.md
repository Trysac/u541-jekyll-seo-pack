# u541-jekyll-seo-pack

Jekyll plugin that writes page metadata, canonical links, a sitemap and structured data, and warns about missing or repeated titles and descriptions.

## Installation

The package is not published. Install it from the repository by adding this line to the `Gemfile` of your site:

```ruby
gem "u541-jekyll-seo-pack", git: "https://github.com/Trysac/u541-jekyll-seo-pack"
```

Then load it with a file `_plugins/seo_pack.rb` containing `require "trysac/jekyll_seo_pack"`.

## Usage

Put the tag once in the `<head>` of a layout:

```liquid
<head>
  {% seo_pack %}
</head>
```

It writes the `<title>` (`Page | Site`), the description (front matter, or the excerpt cut on a full word at 160 characters), the canonical link, the robots element for `noindex: true`, Open Graph elements (`og:image` only when the page has an `image`) and JSON-LD (`BlogPosting` for posts, `WebPage` for pages). `sitemap.xml` is generated in URL order with `lastmod` from the front matter; pages with `sitemap: false` or `noindex: true` are left out.

Each build prints `duplicate title "Hello": /a/, /b/` and `missing description: /c/`. To fail the build instead, set in `_config.yml`:

```yaml
seo_pack:
  strict: true
```

The building blocks can also be used from Ruby:

```ruby
require "trysac/jekyll_seo_pack"
entries = [Trysac::JekyllSeoPack::Audit::Entry.new(url: "/a/", title: "Hello", description: nil)]
puts Trysac::JekyllSeoPack::Audit.problems(entries)
config = { "url" => "https://example.com", "title" => "My Blog" }
puts Trysac::JekyllSeoPack::Head.new(config, { "title" => "Hello", "url" => "/hello/" }).html
```

## Security

See [docs/SECURITY.md](docs/SECURITY.md) for the threat model and its limits.

## How to verify

```sh
bundle install
bundle exec rspec
ruby scripts/check.rb
```

The specs build real fixture sites with `Jekyll::Site#process` in a temporary folder, use no network, and check that two builds give identical bytes.
