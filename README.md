# Siftly::Ai

`siftly-ai` targets AI-themed sales outreach. It is not a generic "AI-written text" detector. Use it when the problem is inbound messages pitching AI agents, copilots, automation services, or AI products.

## Installation

```ruby
gem "siftly"
gem "siftly-ai"
```

```ruby
require "siftly"
require "siftly/ai"
```

Requiring the gem registers its filters. It does not enable them. You still need `config.use ...` or an explicit `filters:` list on `Siftly.check`.

## What This Gem Registers

- `:ai_sales_pitch`
- `:ai_product_spam`

Both filters inspect `value:` only. They do not read `record:` or `context:` for matching.

## Quick Start

```ruby
Siftly.configure do |config|
  config.aggregator = :score
  config.threshold = 0.9

  config.use :ai_sales_pitch
  config.use :ai_product_spam

  config.filter :ai_sales_pitch do |filter|
    filter.weight = 0.3
  end
end

result = Siftly.check(
  value: "We build AI agents for lead generation and appointment setting. Open to a quick call next week?",
  attribute: :message
)

result.spam?                  # => true
result.score                  # => 1.2
result.matches.map(&:filter)  # => [:ai_sales_pitch]
```

If you only want these filters for one check, scope them per call instead of enabling them globally:

```ruby
Siftly.check(
  value: message,
  attribute: :message,
  filters: [:ai_sales_pitch, :ai_product_spam]
)
```

## Filter Reference

### `:ai_sales_pitch`

Use this as the default. It is narrower than `:ai_product_spam` and is designed to avoid flagging every casual mention of AI.

It matches when:

- normalized text contains at least `min_ai_hits` AI terms
- and at least `min_signal_groups` total signal groups are present

Signal groups:

- AI terms
- offer terms
- service terms
- outcome terms
- CTA terms

Default behavior:

- `min_ai_hits` = `1`
- `min_signal_groups` = `3`
- score = `signal_groups * weight`
- `weight` = `0.3`

Configuration keys:

- `ai_terms`
- `offer_terms`
- `service_terms`
- `outcome_terms`
- `cta_terms`
- `min_ai_hits`
- `min_signal_groups`
- `weight`

Important behavior:

- matching is phrase-based after lowercasing and replacing non-alphanumeric characters with spaces
- empty or whitespace-only input returns a non-match and sets `metadata[:insufficient_text] = true`
- a message can mention `ChatGPT` and still not match if it lacks enough sales signals

Example:

```ruby
Siftly.configure do |config|
  config.use :ai_sales_pitch

  config.filter :ai_sales_pitch do |filter|
    filter.min_signal_groups = 4
    filter.weight = 0.25
  end
end
```

### `:ai_product_spam`

Use this when you want a broader keyword blacklist for AI product pitches.

It matches when:

- normalized text hits at least `min_hits` configured keywords

Default behavior:

- built-in keyword list includes phrases such as `ai platform`, `powered by ai`, `chatgpt alternative`, `llm solution`, and `book ai demo`
- `min_hits` = `1`
- score = `matched_terms * weight`
- `weight` = `0.4`

Configuration keys:

- `keywords`
- `min_hits`
- `weight`

Important behavior:

- assigning `keywords` replaces the shipped list; it does not append to it
- matching is normalized phrase search, not regex
- this filter is intentionally broader than `:ai_sales_pitch`, so false positives are more likely if you run it with `aggregator = :any`

Example:

```ruby
Siftly.configure do |config|
  config.use :ai_product_spam

  config.filter :ai_product_spam do |filter|
    filter.min_hits = 2
    filter.weight = 0.25
  end
end
```

## Tuning Advice

- Start with `:ai_sales_pitch` alone if your inbox includes legitimate AI discussion.
- Add `:ai_product_spam` only when you are seeing broad AI tool pitches that the narrower filter misses.
- Keep score-based aggregation. Using both filters with `aggregator = :any` is a lazy setup and will create avoidable false positives.
