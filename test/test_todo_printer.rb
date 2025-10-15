# frozen_string_literal: true

require 'test_helper'

class TestTodoPrinter < Minitest::Test
  def test_version_constant
    assert TodoPrinter::VERSION
    assert_match(/\A\d+\.\d+\.\d+\z/, TodoPrinter::VERSION)
  end

  def test_module_exists
    assert defined?(TodoPrinter)
    assert_kind_of Module, TodoPrinter
  end

  def test_printer_class_exists
    assert defined?(TodoPrinter::Printer)
    assert_kind_of Class, TodoPrinter::Printer
  end

  def test_cli_class_exists
    assert defined?(TodoPrinter::CLI)
    assert_kind_of Class, TodoPrinter::CLI
  end

  def test_apple_reminders_class_exists
    assert defined?(TodoPrinter::AppleReminders)
    assert_kind_of Class, TodoPrinter::AppleReminders
  end

  def test_config_class_exists
    assert defined?(TodoPrinter::Config)
    assert_kind_of Class, TodoPrinter::Config
  end
end
