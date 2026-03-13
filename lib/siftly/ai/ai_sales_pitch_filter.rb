# frozen_string_literal: true

module Siftly
  module Ai
    class AiSalesPitchFilter < Siftly::Filter
      register_as :ai_sales_pitch

      def call(value:, attribute: nil, record: nil, context: {})
        text = Helpers.normalize_text(value)
        metadata = {
          attribute: attribute,
          context_keys: context.keys,
          text_length: text.length
        }

        return result(matched: false, metadata: metadata.merge(insufficient_text: true)) if text.empty?

        ai_hits = Helpers.phrase_hits(text, config.fetch(:ai_terms, Helpers::DEFAULT_AI_TERMS))
        offer_hits = Helpers.phrase_hits(text, config.fetch(:offer_terms, Helpers::DEFAULT_OFFER_TERMS))
        service_hits = Helpers.phrase_hits(text, config.fetch(:service_terms, Helpers::DEFAULT_SERVICE_TERMS))
        outcome_hits = Helpers.phrase_hits(text, config.fetch(:outcome_terms, Helpers::DEFAULT_OUTCOME_TERMS))
        cta_hits = Helpers.phrase_hits(text, config.fetch(:cta_terms, Helpers::DEFAULT_CTA_TERMS))

        min_ai_hits = config.fetch(:min_ai_hits, 1).to_i
        signals = []
        signals << :ai_terms if ai_hits.length >= min_ai_hits
        signals << :offer_terms if offer_hits.any?
        signals << :service_terms if service_hits.any?
        signals << :outcome_terms if outcome_hits.any?
        signals << :cta_terms if cta_hits.any?

        matched = ai_hits.length >= min_ai_hits && signals.length >= config.fetch(:min_signal_groups, 3).to_i

        result(
          matched: matched,
          score: matched ? signals.length * config.fetch(:weight, 0.3).to_f : 0.0,
          reason: matched ? "Message looks like AI services sales outreach" : nil,
          metadata: metadata.merge(
            signals: signals,
            ai_hits: ai_hits,
            offer_hits: offer_hits,
            service_hits: service_hits,
            outcome_hits: outcome_hits,
            cta_hits: cta_hits
          )
        )
      end
    end
  end
end
