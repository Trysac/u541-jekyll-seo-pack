# frozen_string_literal: true

module Trysac
  module JekyllSeoPack
    # Generator that adds `sitemap.xml`: published pages in URL order with `lastmod` from the front matter.
    # Pages with `sitemap: false` or `noindex: true` are left out.
    class Sitemap < Jekyll::Generator
      safe true
      priority :lowest

      # Name of the generated file.
      FILENAME = "sitemap.xml"
      # First lines of the generated file.
      HEADER = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">"

      # Renders sitemap entries as XML.
      #
      # @param entries [Array<Hash>] hashes with `:loc` and optional `:lastmod`
      # @return [String] the XML document
      def self.render(entries)
        "#{[HEADER, *entries.map { |entry| url_xml(entry) }, "</urlset>"].join("\n")}\n"
      end

      # @param entry [Hash] a sitemap entry
      # @return [String] its `<url>` element
      def self.url_xml(entry)
        lastmod = entry[:lastmod] && "<lastmod>#{Support.escape_html(entry[:lastmod])}</lastmod>"
        "  <url><loc>#{Support.escape_html(entry[:loc])}</loc>#{lastmod}</url>"
      end

      # @param site [Jekyll::Site] the site
      # @return [void]
      def generate(site)
        entries = Support.items(site).filter_map { |item| entry_for(site, item) }.uniq.sort_by { |entry| entry[:loc] }
        page = Jekyll::PageWithoutAFile.new(site, site.source, "", FILENAME)
        page.content = self.class.render(entries)
        page.data.merge!("layout" => "none", "sitemap" => false, "render_with_liquid" => false)
        site.pages << page
      end

      private

      def entry_for(site, item)
        data = item.data
        return nil if data["sitemap"] == false || data["noindex"] == true

        { loc: Support.absolute_url(site.config, item.url), lastmod: Support.date_string(data["lastmod"]) }
      end
    end
  end
end
