# frozen_string_literal: true

module Trysac
  module JekyllSeoPack
    # The Liquid tag `{% seo_pack %}`, written once in the `<head>` of a layout.
    class Tag < Liquid::Tag
      # @param context [Liquid::Context] the render context
      # @return [String] the metadata elements of the current page
      def render(context)
        Head.new(context.registers[:site].config, context["page"]).html
      end
    end
  end
end

Liquid::Template.register_tag("seo_pack", Trysac::JekyllSeoPack::Tag)
