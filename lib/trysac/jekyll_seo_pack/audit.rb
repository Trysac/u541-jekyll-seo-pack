# frozen_string_literal: true

# Namespace of the gems of this author.
module Trysac
  module JekyllSeoPack
    # Finds repeated titles and missing descriptions and reports them on each build.
    module Audit
      # A page as seen by the audit.
      Entry = Struct.new(:url, :title, :description, keyword_init: true)

      # Lists the problems of some entries: repeated titles first, then missing descriptions.
      #
      # @param entries [Array<Entry>] the pages
      # @return [Array<String>] one message per problem
      def self.problems(entries)
        duplicate_titles(entries) + missing_descriptions(entries)
      end

      # Audits a site: warns for each problem and raises in strict mode.
      #
      # @param site [Jekyll::Site] the site
      # @return [Array<String>] the problems found
      # @raise [Error] with code `strict_violation` when `seo_pack: {strict: true}` and a problem exists
      def self.run(site)
        found = problems(entries(site))
        found.each { |message| Jekyll.logger.warn("SeoPack:", message) }
        if Support.strict?(site.config) && !found.empty?
          raise Error.new("strict mode: #{found.size} SEO problem(s)", code: "strict_violation")
        end

        found
      end

      # @param site [Jekyll::Site] the site
      # @return [Array<Entry>] the audited pages
      def self.entries(site)
        Support.items(site).map do |item|
          Entry.new(url: item.url, title: Support.presence(item.data["title"]),
                    description: Support.description(item.data["description"], item.data["excerpt"]))
        end
      end

      # @param entries [Array<Entry>] the pages
      # @return [Array<String>] one message per repeated title
      def self.duplicate_titles(entries)
        groups = entries.reject { |entry| entry.title.nil? }.group_by(&:title).sort_by(&:first)
        groups.filter_map do |title, group|
          "duplicate title \"#{title}\": #{group.map(&:url).sort.join(", ")}" if group.size > 1
        end
      end

      # @param entries [Array<Entry>] the pages
      # @return [Array<String>] one message per page without description
      def self.missing_descriptions(entries)
        entries.select { |entry| entry.description.nil? }.map(&:url).sort.map { |url| "missing description: #{url}" }
      end
    end
  end
end
