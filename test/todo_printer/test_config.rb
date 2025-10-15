# frozen_string_literal: true

require 'test_helper'

class TestConfig < Minitest::Test
  def teardown
    cleanup_test_config
  end

  def test_load_with_default_config
    cleanup_test_config

    config = TodoPrinter::Config.load

    assert_equal 'POS80_Series_POS80_Printer_USB', config.dig('printer', 'default_device')
    assert_equal '/dev/cu.usbserial*', config.dig('printer', 'fallback_pattern')
  end

  def test_load_with_custom_config
    custom_config = {
      'printer' => {
        'default_device' => '/dev/custom_printer',
        'fallback_pattern' => '/dev/tty.custom*'
      }
    }

    create_test_config(custom_config)

    config = TodoPrinter::Config.load

    assert_equal '/dev/custom_printer', config.dig('printer', 'default_device')
    assert_equal '/dev/tty.custom*', config.dig('printer', 'fallback_pattern')
  end

  def test_save_config
    test_config = {
      'printer' => {
        'default_device' => 'test_printer'
      }
    }

    TodoPrinter::Config.save(test_config)

    loaded = YAML.load_file(File.expand_path('~/.config/todo_printer/config.yml'))
    assert_equal 'test_printer', loaded.dig('printer', 'default_device')
  end

  def test_default_printer
    custom_config = {
      'printer' => {
        'default_device' => 'my_printer'
      }
    }

    create_test_config(custom_config)

    assert_equal 'my_printer', TodoPrinter::Config.default_printer
  end

  def test_fallback_pattern
    custom_config = {
      'printer' => {
        'fallback_pattern' => '/dev/my_pattern*'
      }
    }

    create_test_config(custom_config)

    assert_equal '/dev/my_pattern*', TodoPrinter::Config.fallback_pattern
  end

  def test_deep_merge
    cleanup_test_config

    partial_config = {
      'printer' => {
        'default_device' => 'custom_device'
        # fallback_pattern should come from defaults
      }
    }

    create_test_config(partial_config)

    config = TodoPrinter::Config.load

    assert_equal 'custom_device', config.dig('printer', 'default_device')
    assert_equal '/dev/cu.usbserial*', config.dig('printer', 'fallback_pattern')
  end

  def test_load_with_invalid_yaml
    config_dir = File.expand_path('~/.config/todo_printer')
    FileUtils.mkdir_p(config_dir)

    config_file = File.join(config_dir, 'config.yml')
    File.write(config_file, 'invalid: yaml: content: :')

    # Should return default config and print warning
    capture_stdout do
      config = TodoPrinter::Config.load
      assert_equal TodoPrinter::Config::DEFAULT_CONFIG, config
    end
  end

  def test_config_constants
    assert TodoPrinter::Config::CONFIG_DIR
    assert TodoPrinter::Config::CONFIG_FILE
    assert TodoPrinter::Config::DEFAULT_CONFIG
  end
end
