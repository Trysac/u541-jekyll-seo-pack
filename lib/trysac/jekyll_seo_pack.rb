# frozen_string_literal: true

require "jekyll"
require "json"
require "time"

require_relative "jekyll_seo_pack/version"
require_relative "jekyll_seo_pack/error"
require_relative "jekyll_seo_pack/support"
require_relative "jekyll_seo_pack/structured_data"
require_relative "jekyll_seo_pack/head"
require_relative "jekyll_seo_pack/tag"
require_relative "jekyll_seo_pack/sitemap"
require_relative "jekyll_seo_pack/audit"

module Trysac
  # Jekyll plugin that writes page metadata, canonical links, a sitemap and structured data,
  # and warns about missing or repeated titles and descriptions.
  module JekyllSeoPack
  end
end

# Public top-level name of the plugin namespace.
JekyllSeoPack = Trysac::JekyllSeoPack

Jekyll::Hooks.register :site, :post_render do |site, _payload|
  JekyllSeoPack::Audit.run(site)
end
