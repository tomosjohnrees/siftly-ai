# frozen_string_literal: true

module Siftly
  module Ai
    module Helpers
      DEFAULT_AI_TERMS = [
        "ai agent",
        "ai agents",
        "ai automation",
        "ai chatbot",
        "chatgpt",
        "openai",
        "claude",
        "gemini",
        "gpt",
        "gpt 4",
        "llm",
        "llms",
        "rag",
        "langchain"
      ].freeze

      DEFAULT_OFFER_TERMS = [
        "we build",
        "i build",
        "we create",
        "i create",
        "we develop",
        "i develop",
        "we help",
        "i help",
        "we offer",
        "i offer",
        "set up",
        "deploy",
        "done for you"
      ].freeze

      DEFAULT_SERVICE_TERMS = [
        "agency",
        "appointment setter",
        "appointment setting",
        "lead gen",
        "lead generation",
        "outreach system",
        "sales bot",
        "voice agent",
        "ai receptionist"
      ].freeze

      DEFAULT_OUTCOME_TERMS = [
        "book more meetings",
        "book more appointments",
        "generate leads",
        "qualify leads",
        "save time",
        "cut costs",
        "reduce costs",
        "automate outreach",
        "replace sdr",
        "pipeline growth",
        "inbound leads",
        "outbound leads"
      ].freeze

      DEFAULT_CTA_TERMS = [
        "quick call",
        "book a call",
        "jump on a call",
        "schedule a call",
        "open to a call",
        "worth a chat",
        "free audit",
        "free consultation",
        "interested",
        "can i send",
        "lets connect"
      ].freeze

      module_function

      def normalize_text(value)
        value.to_s.downcase.gsub(/[^a-z0-9]+/, " ").gsub(/\s+/, " ").strip
      end

      def phrase_hits(text, phrases)
        normalized_text = normalize_text(text)

        Array(phrases).each_with_object([]) do |phrase, hits|
          normalized_phrase = normalize_text(phrase)
          next if normalized_phrase.empty?

          hits << normalized_phrase if normalized_text.match?(phrase_pattern(normalized_phrase))
        end.uniq
      end

      def phrase_pattern(phrase)
        /\b#{Regexp.escape(phrase).gsub("\\ ", "\\s+")}\b/
      end
    end
  end
end
