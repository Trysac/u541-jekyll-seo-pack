# frozen_string_literal: true

module Trysac
  module JekyllSeoPack
    # Builds the schema.org data of a page: `BlogPosting` for posts, `WebPage` otherwise.
    class StructuredData
      # The JSON-LD context.
      CONTEXT = "https://schema.org"

      # @param config [Hash] the site configuration
      # @param page [#[]] the page data
      # @param canonical [String] the canonical address
      # @param description [String, nil] the description
      # @param image [String, nil] the absolute image address
      def initialize(config, page, canonical:, description:, image:)
        @config = config
        @page = page
        @canonical = canonical
        @description = description
        @image = image
      end

      # @return [Hash] the structured data, without empty values
      def to_h
        @page["collection"] == "posts" ? blog_posting : web_page
      end

      private

      def web_page
        { "@context" => CONTEXT, "@type" => "WebPage", "name" => name, "url" => @canonical,
          "description" => @description, "image" => @image }.compact
      end

      def blog_posting
        { "@context" => CONTEXT, "@type" => "BlogPosting", "headline" => name, "url" => @canonical,
          "mainEntityOfPage" => @canonical, "datePublished" => stamp(@page["date"]),
          "dateModified" => stamp(@page["lastmod"]), "description" => @description,
          "image" => @image, "author" => author }.compact
      end

      def name
        Support.presence(@page["title"]) || Support.presence(@config["title"])
      end

      def author
        raw = @page["author"] || @config["author"]
        raw = raw["name"] if raw.is_a?(Hash)
        person = Support.presence(raw)
        person && { "@type" => "Person", "name" => person }
      end

      def stamp(value)
        return nil if value.nil?

        value.respond_to?(:iso8601) ? value.iso8601 : Support.presence(value)
      end
    end
  end
end
