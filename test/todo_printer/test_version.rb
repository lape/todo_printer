# frozen_string_literal: true

require 'test_helper'

class TestVersion < Minitest::Test
  def test_version_format
    assert_match(/\A\d+\.\d+\.\d+\z/, TodoPrinter::VERSION)
  end

  def test_version_components
    parts = TodoPrinter::VERSION.split('.')
    assert_equal 3, parts.length

    parts.each do |part|
      assert_match(/\A\d+\z/, part)
      assert part.to_i >= 0
    end
  end

  def test_version_is_frozen
    assert TodoPrinter::VERSION.frozen?
  end
end
