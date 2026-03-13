# frozen_string_literal: true

require "bundler/setup"

$LOAD_PATH.unshift(File.expand_path("../lib", __dir__))

require "minitest/autorun"
require "siftly"
require "siftly/ai"

class Minitest::Test
  def setup
    super
    Siftly.reset_configuration!
    Siftly::Registry.clear
    Siftly::Ai.register!
  end
end
