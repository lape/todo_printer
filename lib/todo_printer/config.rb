# frozen_string_literal: true

require 'yaml'
require 'fileutils'

module TodoPrinter
  class Config
    CONFIG_DIR = File.expand_path('~/.config/todo_printer')
    CONFIG_FILE = File.join(CONFIG_DIR, 'config.yml')

    DEFAULT_CONFIG = {
      'printer' => {
        'default_device' => 'POS80_Series_POS80_Printer_USB',
        'fallback_pattern' => '/dev/cu.usbserial*'
      }
    }.freeze

    class << self
      def load
        ensure_config_exists
        config = YAML.load_file(CONFIG_FILE) || {}
        deep_merge(DEFAULT_CONFIG, config)
      rescue StandardError => e
        warn "Warning: Could not load config file: #{e.message}"
        DEFAULT_CONFIG
      end

      def save(config)
        ensure_config_dir_exists
        File.write(CONFIG_FILE, YAML.dump(config))
      end

      def default_printer
        config = load
        config.dig('printer', 'default_device')
      end

      def fallback_pattern
        config = load
        config.dig('printer', 'fallback_pattern')
      end

      private

      def ensure_config_exists
        return if File.exist?(CONFIG_FILE)

        ensure_config_dir_exists
        save(DEFAULT_CONFIG)
      end

      def ensure_config_dir_exists
        FileUtils.mkdir_p(CONFIG_DIR)
      end

      def deep_merge(hash1, hash2)
        hash1.merge(hash2) do |_key, oldval, newval|
          if oldval.is_a?(Hash) && newval.is_a?(Hash)
            deep_merge(oldval, newval)
          else
            newval
          end
        end
      end
    end
  end
end
