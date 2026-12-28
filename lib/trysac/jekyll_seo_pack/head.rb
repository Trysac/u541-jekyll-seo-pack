# frozen_string_literal: true

module Trysac
  module JekyllSeoPack
    # Builds the HTML written by the `seo_pack` tag: title, description, canonical link,
    # robots, Open Graph elements and JSON-LD structured data.
    class Head
      # @param config [Hash] the site configuration (`url`, `baseurl`, `title`, `author`)
      # @param page [#[]] the page or document data as seen by Liquid
      def initialize(config, page)
        @config = config
        @page = page
      end

      # @return [String] the HTML elements, one per line
      def html
        [title_tag, description_tag, canonical_tag, robots_tag, *open_graph_tags, json_ld_tag].compact.join("\n")
      end

      private

      def title_tag
        "<title>#{escape(full_title)}</title>" unless full_title.empty?
      end

      def description_tag
        meta("name", "description", description) if description
      end

      def canonical_tag
        %(<link rel="canonical" href="#{escape(canonical)}">)
      end

      def robots_tag
        meta("name", "robots", "noindex") if @page["noindex"] == true
      end

      def open_graph_tags
        [og("title", heading), og("type", post? ? "article" : "website"), og("url", canonical),
         og("description", description), og("site_name", site_title), og("image", image)]
      end

      def og(name, value)
        meta("property", "og:#{name}", value) unless value.to_s.empty?
      end

      def json_ld_tag
        data = StructuredData.new(@config, @page, canonical: canonical, description: description, image: image)
        %(<script type="application/ld+json">#{Support.json_ld(data.to_h)}</script>)
      end

      def meta(attribute, key, value)
        %(<meta #{attribute}="#{key}" content="#{escape(value)}">)
      end

      def page_title
        @page["title"].to_s.strip
      end

      def site_title
        @config["title"].to_s.strip
      end

      def heading
        page_title.empty? ? site_title : page_title
      end

      def full_title
        [page_title, site_title].reject(&:empty?).uniq.join(" | ")
      end

      def post?
        @page["collection"] == "posts"
      end

      def canonical
        Support.absolute_url(@config, @page["url"])
      end

      def description
        Support.description(@page["description"], @page["excerpt"])
      end

      def image
        raw = @page["image"]
        raw = raw["path"] if raw.is_a?(Hash)
        raw = raw.to_s.strip
        return nil if raw.empty?

        return "#{url_scheme}:#{raw}" if raw.start_with?("//")

        raw.match?(%r{\Ahttps?://}i) ? raw : Support.absolute_url(@config, raw)
      end

      def url_scheme
        @config["url"].to_s[/\Ahttps?(?=:)/i] || "https"
      end

      def escape(text)
        Support.escape_html(text)
      end
    end
  end
end
