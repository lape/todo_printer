# frozen_string_literal: true

require 'sqlite3'
require 'date'

module TodoPrinter
  class AppleReminders
    REMINDERS_DB_PATTERN = '~/Library/Group Containers/group.com.apple.reminders/Container_v1/Stores/Data-*.sqlite'
    APPLE_EPOCH = Time.new(2001, 1, 1)

    def self.fetch_todays_reminders
      new.fetch_todays_reminders
    end

    def fetch_todays_reminders
      db_files = find_database_files
      return [] if db_files.empty?

      reminders = []
      today_start = Date.today.to_time - APPLE_EPOCH
      today_end = (Date.today + 1).to_time - APPLE_EPOCH

      db_files.each do |db_file|
        reminders.concat(fetch_reminders_from_db(db_file, today_start, today_end))
      rescue SQLite3::Exception => e
        puts "Error reading database #{File.basename(db_file)}: #{e.message}"
      end

      reminders
    end

    private

    def find_database_files
      db_pattern = File.expand_path(REMINDERS_DB_PATTERN)

      begin
        db_files = Dir.glob(db_pattern)
      rescue Errno::EPERM => e
        puts "Error: No permission to access Reminders. #{e.message}"
        puts "Solution: Add this program to 'Full Disk Access' in System Settings."
        return []
      end

      puts 'No Reminders databases found.' if db_files.empty?

      db_files
    end

    def fetch_reminders_from_db(db_file, today_start, today_end)
      reminders = []
      db = SQLite3::Database.new(db_file, readonly: true)
      db.results_as_hash = true

      query = <<-SQL
        SELECT#{' '}
          r.ZTITLE as title,
          r.ZNOTES as description,
          r.ZPRIORITY as priority,
          r.ZDUEDATE as due_date,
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
        due_date = APPLE_EPOCH + row['due_date']

        priority_text = case row['priority']
                        when 1 then 'High'
                        when 5 then 'Medium'
                        when 9 then 'Low'
                        end

        reminders << {
          title: row['title'],
          description: row['description'],
          priority: priority_text,
          due_date: due_date,
          list: row['list_name']
        }
      end

      db.close
      reminders
    end
  end
end
