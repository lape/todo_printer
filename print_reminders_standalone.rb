#!/usr/bin/env ruby
# frozen_string_literal: true

# Standalone script that can be added to Full Disk Access
# This avoids the complexity of rbenv/bundler permissions

require 'sqlite3'
require 'date'
require 'time'

REMINDERS_DB_PATTERN = '~/Library/Group Containers/group.com.apple.reminders/Container_v1/Stores/Data-*.sqlite'
APPLE_EPOCH = Time.new(2001, 1, 1)
PRINTER_DEVICE = ENV['TODO_PRINTER_DEVICE'] || 'POS80_Series_POS80_Printer_USB'

def find_printer
  # Try the default printer
  return PRINTER_DEVICE if File.exist?(PRINTER_DEVICE) || system("lpstat -p #{PRINTER_DEVICE} > /dev/null 2>&1")

  # Look for USB serial devices
  devices = Dir.glob('/dev/cu.usbserial*') + Dir.glob('/dev/tty.usbserial*')
  devices.first || PRINTER_DEVICE
end

def print_todo(printer_path, reminder)
  esc = "\x1B"
  gs = "\x1D"

  data = ''
  data += "#{esc}@" # Initialize printer
  data += "#{esc}a\x01" # Center align
  data += "#{' ' * 32}\n" # Feed some blank space at the beginning
  data += "#{'-' * 32}\n\n"
  data += "#{esc}a\x01"  # Center align
  data += "#{esc}!\x10"  # Double height
  data += "#{reminder[:title]}\n"
  data += "#{esc}!\x00"  # Normal
  data += "\n"

  data += "#{reminder[:description]}\n\n" if reminder[:description]

  data += "Priority: #{reminder[:priority]}\n" if reminder[:priority]
  data += "List: #{reminder[:list]}\n" if reminder[:list]
  data += "\n#{'-' * 32}\n"
  data += "#{Time.now.strftime('%Y-%m-%d %H:%M')}\n"
  data += "\n\n\n\n\n\n\n"
  data += "#{gs}V\x01" # Cut paper

  encoded_data = data.encode('CP850', 'UTF-8', invalid: :replace, undef: :replace, replace: '?')

  if File.exist?(printer_path)
    File.binwrite(printer_path, encoded_data)
  else
    # Use pipe to send data to lpr
    IO.popen("lpr -P #{printer_path}", 'w') do |pipe|
      pipe.write(encoded_data)
    end
  end
rescue StandardError => e
  puts "Print error: #{e.message}"
end

def fetch_reminders
  db_files = Dir.glob(File.expand_path(REMINDERS_DB_PATTERN))

  if db_files.empty?
    puts 'No Reminders database found.'
    return []
  end

  reminders = []
  today_start = Date.today.to_time - APPLE_EPOCH
  today_end = (Date.today + 1).to_time - APPLE_EPOCH

  db_files.each do |db_file|
    db = SQLite3::Database.new(db_file, readonly: true)
    db.results_as_hash = true

    query = <<-SQL
      SELECT#{' '}
        r.ZTITLE as title,
        r.ZNOTES as description,
        r.ZPRIORITY as priority,
        l.ZNAME as list_name
      FROM ZREMCDREMINDER r
      LEFT JOIN ZREMCDBASELIST l ON r.ZLIST = l.Z_PK
      WHERE r.ZCOMPLETED = 0#{' '}
        AND r.ZMARKEDFORDELETION = 0
        AND r.ZDUEDATE IS NOT NULL
        AND r.ZDUEDATE >= ?
        AND r.ZDUEDATE < ?
    SQL

    db.execute(query, [today_start, today_end]) do |row|
      priority_text = case row['priority']
                      when 1 then 'High'
                      when 5 then 'Medium'
                      when 9 then 'Low'
                      end

      reminders << {
        title: row['title'],
        description: row['description'],
        priority: priority_text,
        list: row['list_name']
      }
    end

    db.close
  rescue SQLite3::Exception => e
    puts "Database error: #{e.message}"
  end

  reminders
rescue Errno::EPERM => e
  puts "Error: No permission to access Reminders. #{e.message}"
  puts "Solution: Add #{$PROGRAM_NAME} to 'Full Disk Access' in System Settings."
  []
end

# Main execution
printer = find_printer
reminders = fetch_reminders

if reminders.empty?
  puts 'No reminders due today.'
else
  puts "Printing #{reminders.length} reminder(s)..."
  reminders.each_with_index do |reminder, i|
    puts "- #{reminder[:title]}"
    print_todo(printer, reminder)
    sleep(0.5) if i < reminders.length - 1
  end
end
