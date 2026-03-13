# frozen_string_literal: true

require_relative "lib/siftly/ai/version"

Gem::Specification.new do |spec|
  spec.name = "siftly-ai"
  spec.version = Siftly::Ai::VERSION
  spec.authors = ["Tomos Rees"]

  spec.summary = "AI-sales spam filters for the Siftly spam filtering core."
  spec.description = "Siftly::Ai detects AI-themed sales outreach and automation pitches using deterministic, configurable heuristics."
  spec.homepage = "https://github.com/tomosjohnrees/siftly-ai"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2"

  spec.metadata["source_code_uri"] = spec.homepage

  spec.files = Dir.glob("{lib,test}/**/*") + %w[Gemfile LICENSE README.md Rakefile siftly-ai.gemspec]
  spec.require_paths = ["lib"]

  spec.add_dependency "siftly", "~> 0.1.0"

  spec.add_development_dependency "minitest", "= 6.0.2"
  spec.add_development_dependency "rake", "~> 13.0"
end
