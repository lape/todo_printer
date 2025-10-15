# frozen_string_literal: true

require 'date'
require_relative 'config'

module TodoPrinter
  class Printer
    ESC = "\x1B"
    GS = "\x1D"

    attr_reader :printer_path

    def initialize(printer_path = nil)
      @printer_path = printer_path || detect_printer
    end

    def print_todo(todo_item)
      data = ''

      data += "#{ESC}a\x01"
      data += "#{' ' * 80}\n"
      data += "#{'-' * 32}\n\n"

      data += "#{ESC}a\x01"
      data += "#{ESC}!\x10"
      wrap_text(todo_item[:title], 32).each do |line|
        data += "#{ESC}a\x01"
        data += "#{line}\n"
      end
      data += "#{ESC}!\x00"
      data += "\n"

      if todo_item[:description] && !todo_item[:description].empty?
        wrap_text(todo_item[:description], 32).each do |line|
          data += "#{line}\n"
        end
        data += "\n"
      end

      data += "Priority: #{todo_item[:priority]}\n\n" if todo_item[:priority]
      data += "Due: #{todo_item[:due_date].strftime('%Y-%m-%d')}\n\n" if todo_item[:due_date]
      data += "List: #{todo_item[:list]}\n\n" if todo_item[:list]

      data += "#{ESC}a\x01"
      data += "#{'-' * 32}\n"
      data += "#{ESC}a\x01"
      data += "#{DateTime.now.strftime('%Y-%m-%d %H:%M')}\n\n\n\n"

      data += " \n\n\n\n\n\n\n"
      data += "#{GS}V\x01"

      send_to_printer(data)
    end

    def print_reminders(reminders)
      reminders.each do |reminder|
        puts "- #{reminder[:title]}"
        print_todo(reminder)
        sleep(0.5)
      end
    end

    private

    def detect_printer
      default = Config.default_printer

      # If the default printer exists as a device file or is a CUPS printer, use it
      return default if File.exist?(default) || system("lpstat -p #{default} > /dev/null 2>&1")

      # Otherwise, try to find a USB serial device
      fallback_pattern = Config.fallback_pattern
      devices = Dir.glob(fallback_pattern)

      if devices.empty?
        # Fall back to the configured default anyway
        default
      else
        devices.first
      end
    end

    def send_to_printer(data)
      encoded_data = data.encode('CP850', 'UTF-8', invalid: :replace, undef: :replace, replace: '?')

      if @printer_path.nil?
        raise Error, "No printer found. Please specify a printer path with -p.\n" \
                     "Try 'todo_printer --list-printers' to see available printers."
      elsif File.exist?(@printer_path)
        # Direct device file (e.g., /dev/cu.usbserial*)
        File.binwrite(@printer_path, encoded_data)
      elsif system('which lpr > /dev/null 2>&1')
        # Use lpr if available (for CUPS printers)
        IO.popen("lpr -P #{@printer_path}", 'w') do |pipe|
          pipe.write(encoded_data)
        end
      else
        raise Error, "Printer '#{@printer_path}' not found or lpr not installed.\n" \
                     'For CUPS printers, install CUPS with: brew install cups'
      end
    rescue Errno::EACCES
      raise Error, "No permission to access printer '#{@printer_path}'.\n" \
                   "Try: sudo chmod 666 #{@printer_path}"
    rescue Error => e
      # Re-raise our own errors without modification
      raise e
    rescue StandardError => e
      raise Error, "Print error: #{e.message}\n" \
                   "Try 'todo_printer --list-printers' to see available printers"
    end

    def wrap_text(text, width)
      return [] unless text

      paragraphs = text.split("\n")
      lines = []

      paragraphs.each do |paragraph|
        if paragraph.empty?
          lines << ''
        else
          words = paragraph.split
          current_line = ''

          words.each do |word|
            if "#{current_line} #{word}".length <= width
              current_line += ' ' unless current_line.empty?
              current_line += word
            else
              lines << current_line unless current_line.empty?
              current_line = word
            end
          end

          lines << current_line unless current_line.empty?
        end
      end

      lines
    end
  end
end
