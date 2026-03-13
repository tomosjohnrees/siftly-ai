# frozen_string_literal: true

require "siftly"

require_relative "ai/version"
require_relative "ai/helpers"
require_relative "ai/ai_sales_pitch_filter"
require_relative "ai/ai_product_spam_filter"

module Siftly
  module Ai
    FILTERS = [
      AiSalesPitchFilter,
      AiProductSpamFilter
    ].freeze

    def self.register!
      FILTERS.each do |filter|
        Siftly::Registry.register(filter, replace: true, metadata: { plugin: :ai })
      end
    end
  end
end

Siftly::Ai.register!
