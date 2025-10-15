# frozen_string_literal: true

require 'test_helper'

class TestPrinter < Minitest::Test
  def setup
    @temp_file = Tempfile.new(['printer_test', '.txt'])
    @printer = TodoPrinter::Printer.new(@temp_file.path)
  end

  def teardown
    @temp_file.close
    @temp_file.unlink
  end

  def test_initialization_with_device
    assert_equal @temp_file.path, @printer.printer_path
  end

  def test_initialization_without_device_finds_default
    printer = TodoPrinter::Printer.new
    device = printer.printer_path
    assert device
  end

  def test_print_todo_basic
    todo = {
      title: 'Test Todo',
      description: 'Test Description',
      priority: 'High'
    }
    @printer.print_todo(todo)

    @temp_file.rewind
    output = @temp_file.read

    assert_includes output, 'Test Todo'
    assert_includes output, 'Test Description'
    assert_includes output, 'High'
  end

  def test_print_todo_without_description
    todo = {
      title: 'Test Todo',
      priority: 'Medium'
    }
    @printer.print_todo(todo)

    @temp_file.rewind
    output = @temp_file.read

    assert_includes output, 'Test Todo'
    assert_includes output, 'Medium'
  end

  def test_print_todo_without_priority
    todo = {
      title: 'Test Todo',
      description: 'Description'
    }
    @printer.print_todo(todo)

    @temp_file.rewind
    output = @temp_file.read

    assert_includes output, 'Test Todo'
    assert_includes output, 'Description'
    refute_includes output, 'Priority:'
  end

  def test_text_wrapping
    long_text = 'This is a very long text that should be wrapped to fit the thermal printer width of 32 characters per line'
    wrapped = @printer.send(:wrap_text, long_text, 32)

    wrapped.each do |line|
      assert line.length <= 32, "Line too long: #{line}"
    end

    assert wrapped.join(' ').include?(long_text), 'Text content was lost during wrapping'
  end

  def test_wrap_text_returns_empty_for_nil
    wrapped = @printer.send(:wrap_text, nil, 32)
    assert_equal [], wrapped
  end

  def test_detect_printer
    # Test that detect_printer returns something
    device = @printer.send(:detect_printer)
    assert device
  end

  def test_printer_with_nil_initializes
    printer = TodoPrinter::Printer.new(nil)
    assert printer.printer_path
  end

  def test_escape_sequences_in_output
    todo = { title: 'Test' }
    @printer.print_todo(todo)

    @temp_file.rewind
    output = @temp_file.read.force_encoding('BINARY')

    # Check for ESC/POS commands
    assert_includes output, "\x1B"  # ESC character
    assert_includes output, "\x1D"  # GS character
  end

  def test_print_reminders
    reminders = [
      { title: 'Reminder 1', priority: 'High' },
      { title: 'Reminder 2', description: 'Description' }
    ]

    # Create separate temp files for each reminder
    temp_files = []
    printer_count = 0

    # Mock the print_todo method to capture each print separately
    @printer.stub :print_todo, lambda { |reminder|
      temp_files[printer_count] = Tempfile.new(['reminder_test', '.txt'])
      printer = TodoPrinter::Printer.new(temp_files[printer_count].path)
      printer.print_todo(reminder)
      printer_count += 1
    } do
      output = capture_stdout do
        @printer.print_reminders(reminders)
      end

      assert_includes output, 'Reminder 1'
      assert_includes output, 'Reminder 2'
    end

    # Check that both reminders were printed
    assert_equal 2, temp_files.length

    # Clean up temp files
    temp_files.each do |f|
      f.close
      f&.unlink
    end
  end
end
