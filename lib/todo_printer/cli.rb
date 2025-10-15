# frozen_string_literal: true

require 'optparse'
require 'date'
require 'English'

module TodoPrinter
  class CLI
    def self.run(args = ARGV)
      new.run(args)
    end

    def run(args)
      options = parse_options(args)

      if options[:list_printers]
        list_available_printers
        return
      end

      printer = Printer.new(options[:printer])

      if options[:reminders]
        print_apple_reminders(printer)
      elsif options[:title]
        print_single_todo(printer, options)
      else
        interactive_mode(printer)
      end
    end

    private

    def parse_options(args)
      options = {}

      OptionParser.new do |opts|
        opts.banner = 'Usage: todo_printer [options]'

        opts.on('-p', '--printer PATH', 'Printer path (default: auto-detect)') do |path|
          options[:printer] = path
        end

        opts.on('-t', '--title TITLE', 'Todo title') do |title|
          options[:title] = title.gsub('\\n', "\n")
        end

        opts.on('-d', '--description DESC', 'Todo description') do |desc|
          options[:description] = desc.gsub('\\n', "\n")
        end

        opts.on('--priority PRIORITY', 'Priority (High/Medium/Low)') do |priority|
          options[:priority] = priority
        end

        opts.on('--due DATE', 'Due date (YYYY-MM-DD)') do |date|
          options[:due_date] = Date.parse(date)
        end

        opts.on('-r', '--reminders', 'Print Apple Reminders due today') do
          options[:reminders] = true
        end

        opts.on('-l', '--list-printers', 'List available printers') do
          options[:list_printers] = true
        end

        opts.on('-h', '--help', 'Show this help') do
          puts opts
          exit
        end

        opts.on('-v', '--version', 'Show version') do
          puts "todo_printer #{VERSION}"
          exit
        end
      end.parse!(args)

      options
    end

    def print_apple_reminders(printer)
      reminders = AppleReminders.fetch_todays_reminders

      if reminders.empty?
        puts 'No reminders found for today.'
        return
      end

      puts "#{reminders.length} reminder(s) found for today:"
      printer.print_reminders(reminders)
    end

    def print_single_todo(printer, options)
      todo = {
        title: options[:title],
        description: options[:description],
        priority: options[:priority],
        due_date: options[:due_date]
      }
      printer.print_todo(todo)
    end

    def interactive_mode(printer)
      puts 'Enter todo title:'
      title = gets.chomp

      puts 'Description (optional, press Enter for none):'
      description = gets.chomp

      puts 'Priority (High/Medium/Low, press Enter for none):'
      priority = gets.chomp
      priority = nil if priority.empty?

      puts 'Due date (YYYY-MM-DD, press Enter for none):'
      due_input = gets.chomp
      due_date = due_input.empty? ? nil : Date.parse(due_input)

      todo = {
        title: title,
        description: description.empty? ? nil : description,
        priority: priority,
        due_date: due_date
      }

      printer.print_todo(todo)
      puts 'Todo printed!'
    end

    def list_available_printers
      puts "Available printers:\n\n"

      # USB Serial devices
      usb_serial = Dir.glob('/dev/cu.usbserial*') + Dir.glob('/dev/tty.usbserial*')
      if usb_serial.any?
        puts 'USB Serial devices (ESC/POS printers):'
        usb_serial.each { |device| puts "  #{device}" }
        puts
      end

      # USB printer devices
      usb_printers = Dir.glob('/dev/usb/lp*')
      if usb_printers.any?
        puts 'USB printers:'
        usb_printers.each { |device| puts "  #{device}" }
        puts
      end

      # CUPS printers
      cups_output = `lpstat -p 2>/dev/null`.force_encoding('UTF-8')
      unless cups_output.empty?
        puts 'CUPS printers:'
        cups_output.each_line do |line|
          if line =~ /printer\s+['“„]([^'"“„]+)['"”]/i
            printer_name = ::Regexp.last_match(1)
            puts "  #{printer_name}"
          end
        end
        puts
      end

      if usb_serial.empty? && usb_printers.empty? && cups_output.empty?
        puts 'No printers found.'
        puts "\nHints:"
        puts '- Make sure your printer is connected and powered on'
        puts "- For USB printers: Check 'System Information' > 'USB'"
        puts "- For network printers: Use 'System Preferences' > 'Printers & Scanners'"
      else
        puts "\nUsage:"
        puts "  todo_printer -p <PRINTER_PATH> -t 'My Todo'"
      end
    end
  end
end
