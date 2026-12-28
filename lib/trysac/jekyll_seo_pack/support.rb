# frozen_string_literal: true

module Trysac
  module JekyllSeoPack
    # Pure helper functions shared by the tag, the sitemap generator and the audit.
    module Support
      # Largest text, in bytes, accepted by {plain_text}.
      MAX_TEXT_BYTES = 1_000_000
      # Longest generated description, in characters.
      DESCRIPTION_LIMIT = 160
      # Number of excerpt characters examined when a description is generated.
      EXCERPT_WINDOW = 10_000
      # Replacement of each character escaped in HTML.
      HTML_ESCAPES = { "&" => "&amp;", "<" => "&lt;", ">" => "&gt;", "\"" => "&quot;", "'" => "&#39;" }.freeze
      # Entities decoded by {unescape_html}.
      HTML_ENTITIES = {
        "&lt;" => "<", "&gt;" => ">", "&quot;" => "\"", "&#39;" => "'", "&nbsp;" => " ", "&amp;" => "&"
      }.freeze
      # File extensions of the pages that are real HTML documents.
      INDEXABLE_EXTENSIONS = ["", ".html", ".htm"].freeze

      # Escapes a text for HTML text and attribute values.
      #
      # @param text [#to_s] the text
      # @return [String] the escaped text
      def self.escape_html(text)
        text.to_s.gsub(/[&<>"']/, HTML_ESCAPES)
      end

      # Decodes the entities written by {escape_html} (and a non-breaking space), in a single pass.
      #
      # @param text [#to_s] the text
      # @return [String] the decoded text
      def self.unescape_html(text)
        text.to_s.gsub(/&(?:lt|gt|quot|#39|nbsp|amp);/, HTML_ENTITIES)
      end

      # Returns the stripped text, or nil when it is blank.
      #
      # @param value [#to_s] the value
      # @return [String, nil] the stripped text or nil
      def self.presence(value)
        text = value.to_s.strip
        text.empty? ? nil : text
      end

      # Removes HTML tags, decodes entities and collapses whitespace.
      #
      # @param text [#to_s] HTML or text
      # @return [String] plain text
      # @raise [Error] with code `text_too_large` above {MAX_TEXT_BYTES} bytes
      def self.plain_text(text)
        text = text.to_s
        if text.bytesize > MAX_TEXT_BYTES
          raise Error.new("text exceeds #{MAX_TEXT_BYTES} bytes",
                          code: "text_too_large")
        end

        unescape_html(text.gsub(/<[^>]*>/m, " ")).gsub(/\s+/, " ").strip
      end

      # Cuts a text on a full word so that it has at most `limit` characters.
      #
      # @param text [String] plain text
      # @param limit [Integer] maximum length
      # @return [String] the text, unchanged when short enough
      def self.truncate(text, limit = DESCRIPTION_LIMIT)
        return text if text.length <= limit
        return text[0, limit].rstrip if text[limit].match?(/\s/)

        text[0, limit].sub(/\s+\S*\z/, "")
      end

      # Chooses the description: the front matter one, else the excerpt without HTML.
      #
      # @param front_matter [#to_s, nil] the `description` front matter value
      # @param excerpt [#to_s, nil] the excerpt
      # @return [String, nil] the description, or nil when there is none
      def self.description(front_matter, excerpt)
        own = front_matter.to_s.gsub(/\s+/, " ").strip
        return own unless own.empty?

        text = plain_text(excerpt.to_s[0, EXCERPT_WINDOW])
        text.empty? ? nil : truncate(text)
      end

      # Joins `url`, `baseurl` and a page path into an absolute address, without `index.html`
      # and without double slashes.
      #
      # @param config [Hash] the site configuration
      # @param path [#to_s, nil] the page path
      # @return [String] the absolute address
      def self.absolute_url(config, path)
        base = config["url"].to_s.sub(%r{/+\z}, "")
        path = path.to_s.sub(%r{(\A|/)index\.html\z}, '\1')
        segments = [config["baseurl"], path].flat_map { |part| part.to_s.split("/") }.reject(&:empty?)
        url = [base, *segments].join("/")
        path.empty? || path.end_with?("/") ? "#{url}/" : url
      end

      # Formats a front matter date as `YYYY-MM-DD`.
      #
      # @param value [Date, Time, #to_s, nil] the value
      # @return [String, nil] the formatted date, or nil when absent
      def self.date_string(value)
        return nil if value.nil?

        value.respond_to?(:strftime) ? value.strftime("%Y-%m-%d") : presence(value)
      end

      # Serializes data as JSON that cannot close a script element.
      #
      # @param data [Hash] the structured data
      # @return [String] JSON with `<`, `>`, `&` and line separators written as unicode escapes
      def self.json_ld(data)
        JSON.generate(data).gsub(/[<>&\u2028\u2029]/) { |char| format("\\u%04x", char.ord) }
      end

      # Tells whether strict mode is enabled by `seo_pack: {strict: true}`.
      #
      # @param config [Hash] the site configuration
      # @return [Boolean] true in strict mode
      def self.strict?(config)
        options = config["seo_pack"]
        options.is_a?(Hash) && options["strict"] == true
      end

      # Lists the pages and posts that are HTML documents.
      #
      # @param site [Jekyll::Site] the site
      # @return [Array] pages and documents
      def self.items(site)
        (site.pages + site.posts.docs).select { |item| INDEXABLE_EXTENSIONS.include?(File.extname(item.url.to_s)) }
      end
    end
  end
end
