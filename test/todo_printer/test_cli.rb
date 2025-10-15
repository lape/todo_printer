# frozen_string_literal: true

require 'test_helper'

class TestCLI < Minitest::Test
  def setup
    @temp_file = Tempfile.new(['cli_test', '.txt'])
  end

  def teardown
    @temp_file.close
    @temp_file.unlink
    cleanup_test_config
  end

  def test_parse_help_option
    output = capture_stdout do
      assert_raises(SystemExit) do
        with_argv(['--help']) do
          TodoPrinter::CLI.run
        end
      end
    end

    assert_includes output, 'Usage:'
    assert_includes output, '-t, --title'
    assert_includes output, '-d, --description'
    assert_includes output, '--priority'
  end

  def test_parse_version_option
    output = capture_stdout do
      assert_raises(SystemExit) do
        with_argv(['--version']) do
          TodoPrinter::CLI.run
        end
      end
    end

    assert_includes output, TodoPrinter::VERSION
  end

  def test_run_with_title
    with_argv(['-t', 'Test', '-p', @temp_file.path]) do
      TodoPrinter::CLI.run
    end

    @temp_file.rewind
    output = @temp_file.read

    assert_includes output, 'Test'
  end

  def test_run_list_printers
    output = capture_stdout do
      with_argv(['--list-printers']) do
        TodoPrinter::CLI.run
      end
    end

    assert_includes output, 'Available printers:'
  end

  def test_run_with_all_options
    with_argv([
                '-t', 'Test Todo',
                '-d', 'Test Description',
                '--priority', 'High',
                '-p', @temp_file.path
              ]) do
      TodoPrinter::CLI.run
    end

    @temp_file.rewind
    output = @temp_file.read

    assert_includes output, 'Test Todo'
    assert_includes output, 'Test Description'
    assert_includes output, 'High'
  end

  def test_run_with_reminders_no_permission
    output = capture_stdout do
      with_argv(['--reminders', '-p', @temp_file.path]) do
        TodoPrinter::CLI.run
      end
    end

    # Should either show no reminders or a permission error
    assert output.length.positive?
  end

  def test_interactive_mode_mock
    $stdin = StringIO.new("Test Todo\nTest Description\nHigh\n\n")

    capture_stdout do
      with_argv(['-p', @temp_file.path]) do
        TodoPrinter::CLI.run
      end
    end

    @temp_file.rewind
    output = @temp_file.read

    assert_includes output, 'Test Todo'
    assert_includes output, 'Test Description'
    assert_includes output, 'High'
  ensure
    $stdin = STDIN
  end

  def test_invalid_date_format
    assert_raises(Date::Error) do
      with_argv(['--due', 'invalid-date', '-t', 'Test', '-p', @temp_file.path]) do
        TodoPrinter::CLI.run
      end
    end
  end

  def test_newline_handling_in_title
    with_argv(['-t', 'Line1\\nLine2', '-p', @temp_file.path]) do
      TodoPrinter::CLI.run
    end

    @temp_file.rewind
    output = @temp_file.read

    assert_includes output, 'Line1'
    assert_includes output, 'Line2'
  end

  def test_newline_handling_in_description
    with_argv(['-t', 'Test', '-d', 'Desc1\\nDesc2', '-p', @temp_file.path]) do
      TodoPrinter::CLI.run
    end

    @temp_file.rewind
    output = @temp_file.read

    assert_includes output, 'Test'
    assert_includes output, 'Desc1'
    assert_includes output, 'Desc2'
  end
end
