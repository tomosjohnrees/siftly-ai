# frozen_string_literal: true

module Siftly
  module Ai
    class AiProductSpamFilter < Siftly::Filter
      register_as :ai_product_spam

      DEFAULT_KEYWORDS = [
        "ai tool",
        "ai solution",
        "ai software",
        "ai platform",
        "ai service",
        "artificial intelligence tool",
        "machine learning solution",
        "ai automation",
        "ai chatbot",
        "ai assistant",
        "ai writer",
        "ai content generator",
        "ai copywriting",
        "ai marketing tool",
        "ai sales tool",
        "ai customer service",
        "ai analytics",
        "ai powered",
        "powered by ai",
        "revolutionize with ai",
        "transform your business with ai",
        "ai transformation",
        "chatgpt alternative",
        "gpt tool",
        "llm solution",
        "generative ai",
        "ai image generator",
        "ai video generator",
        "ai voice generator",
        "deepfake",
        "ai integration",
        "custom ai solution",
        "enterprise ai",
        "ai consulting",
        "ai implementation",
        "ai deployment",
        "train your own ai",
        "ai model",
        "prompt engineering service",
        "ai workflow",
        "no code ai",
        "ai api",
        "ai subscription",
        "ai pricing",
        "try our ai",
        "free ai trial",
        "ai demo",
        "book ai demo"
      ].freeze

      def call(value:, attribute: nil, record: nil, context: {})
        text = Helpers.normalize_text(value)
        keywords = Array(config.fetch(:keywords, DEFAULT_KEYWORDS))
        matched_terms = Helpers.phrase_hits(text, keywords)
        min_hits = config.fetch(:min_hits, 1).to_i
        matched = matched_terms.length >= min_hits

        result(
          matched: matched,
          score: matched ? matched_terms.length * config.fetch(:weight, 0.4).to_f : 0.0,
          reason: matched ? "Message contains AI product spam keywords" : nil,
          metadata: {
            matched_terms: matched_terms,
            attribute: attribute,
            context_keys: context.keys
          }
        )
      end
    end
  end
end
