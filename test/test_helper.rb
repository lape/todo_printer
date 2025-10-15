# frozen_string_literal: true

require 'bundler/setup'
require 'minitest/autorun'
require 'minitest/pride'
require 'minitest/stub_any_instance'
require 'tempfile'
require 'fileutils'

$LOAD_PATH.unshift File.expand_path('../lib', __dir__)
require 'todo_printer'

module Minitest
  class Test
    def create_test_config(content = {})
      config_dir = File.expand_path('~/.config/todo_printer')
      FileUtils.mkdir_p(config_dir)

      config_file = File.join(config_dir, 'config.yml')
      File.write(config_file, content.to_yaml)

      config_file
    end

    def cleanup_test_config
      config_file = File.expand_path('~/.config/todo_printer/config.yml')
      FileUtils.rm_f(config_file)
    end

    def capture_stdout
      original = $stdout
      $stdout = StringIO.new
      yield
      $stdout.string
    ensure
      $stdout = original
    end

    def with_argv(args)
      original = ARGV.dup
      ARGV.clear
      ARGV.concat(args)
      yield
    ensure
      ARGV.clear
      ARGV.concat(original)
    end
  end
end
