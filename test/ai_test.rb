# frozen_string_literal: true

require_relative "test_helper"

class SiftlyAiTest < Minitest::Test
  def test_ai_product_spam_filter_matches_imported_keyword_list
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :ai_product_spam
      config.filter :ai_product_spam do |filter|
        filter.weight = 0.4
      end
    end

    result = Siftly.check(value: "Try our AI platform today and book AI demo access for your team.")

    assert result.spam?
    assert_equal [:ai_product_spam], result.matches.map(&:filter)
    assert_includes result.matches.first.metadata[:matched_terms], "ai platform"
    assert_includes result.matches.first.metadata[:matched_terms], "book ai demo"
  end

  def test_ai_product_spam_filter_does_not_flag_generic_ai_discussion
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :ai_product_spam
    end

    result = Siftly.check(value: "We are discussing AI safety research and model evaluation criteria.")

    refute result.spam?
    assert_empty result.matches
  end

  def test_ai_sales_pitch_filter_detects_ai_outreach
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :ai_sales_pitch
      config.filter :ai_sales_pitch do |filter|
        filter.weight = 0.3
      end
    end

    result = Siftly.check(
      value: "We build AI agents for lead generation and appointment setting. Open to a quick call next week?"
    )

    assert result.spam?
    assert_in_delta 1.2, result.score, 0.001
    assert_equal [:ai_sales_pitch], result.matches.map(&:filter)
    assert_equal %i[ai_terms cta_terms offer_terms service_terms], result.matches.first.metadata[:signals].sort
  end

  def test_ai_sales_pitch_filter_ignores_legitimate_ai_discussion
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :ai_sales_pitch
    end

    result = Siftly.check(
      value: "We are comparing OpenAI and Claude for an internal RAG prototype. Any advice on evaluation criteria?"
    )

    refute result.spam?
    assert_empty result.matches
  end

  def test_ai_sales_pitch_filter_can_be_tightened_with_custom_terms
    Siftly.configure do |config|
      config.aggregator = :score
      config.threshold = 1.0
      config.use :ai_sales_pitch
      config.filter :ai_sales_pitch do |filter|
        filter.ai_terms = ["copilot"]
        filter.offer_terms = ["we built"]
        filter.service_terms = ["support desk"]
        filter.outcome_terms = ["cut costs"]
        filter.cta_terms = ["book a call"]
        filter.min_signal_groups = 4
        filter.weight = 0.25
      end
    end

    result = Siftly.check(
      value: "We built a Copilot support desk that can cut costs. Want to book a call?"
    )

    assert result.spam?
    assert_in_delta 1.25, result.score, 0.001
    assert_equal ["copilot"], result.matches.first.metadata[:ai_hits]
  end
end
