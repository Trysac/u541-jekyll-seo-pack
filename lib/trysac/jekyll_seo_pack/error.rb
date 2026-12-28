# frozen_string_literal: true

module Trysac
  module JekyllSeoPack
    # Base error of the library.
    class Error < StandardError
      # @return [String] stable machine-readable error code
      attr_reader :code

      # @param message [String] short description, cut at 200 characters
      # @param code [String] stable machine-readable code
      def initialize(message = "SEO pack error", code: "seo_pack_error")
        super(message.to_s[0, 200])
        @code = code
      end
    end
  end
end
