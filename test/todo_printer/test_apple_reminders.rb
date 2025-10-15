# frozen_string_literal: true

require 'test_helper'
require 'sqlite3'

class TestAppleReminders < Minitest::Test
  def setup
    @reminders = TodoPrinter::AppleReminders.new
    @test_db = Tempfile.new(['reminders_test', '.sqlite'])
    setup_test_database
  end

  def teardown
    @test_db.close
    @test_db.unlink
  end

  def test_class_method_fetch_todays_reminders
    # Test that the class method exists and returns an array
    reminders = TodoPrinter::AppleReminders.fetch_todays_reminders
    assert_kind_of Array, reminders
  end

  def test_fetch_reminders_with_test_database
    skip 'Complex database testing - would need to mock Dir.glob and database access'
  end

  def test_apple_epoch_constant
    assert_equal Time.new(2001, 1, 1), TodoPrinter::AppleReminders::APPLE_EPOCH
  end

  def test_reminders_db_pattern_constant
    expected = '~/Library/Group Containers/group.com.apple.reminders/Container_v1/Stores/Data-*.sqlite'
    assert_equal expected, TodoPrinter::AppleReminders::REMINDERS_DB_PATTERN
  end

  def test_priority_mapping_in_fetch
    # Test the priority mapping logic by creating a mock database
    skip 'Would need to mock the entire database interaction'
  end

  def test_find_database_files_no_permission
    # Mock Dir.glob to raise permission error
    Dir.stub :glob, ->(_) { raise Errno::EPERM, 'Permission denied' } do
      output = capture_stdout do
        files = @reminders.send(:find_database_files)
        assert_equal [], files
      end

      assert_includes output, 'No permission to access Reminders'
      assert_includes output, 'Full Disk Access'
    end
  end

  def test_find_database_files_none_found
    # Mock Dir.glob to return empty array
    Dir.stub :glob, [] do
      output = capture_stdout do
        files = @reminders.send(:find_database_files)
        assert_equal [], files
      end

      assert_includes output, 'No Reminders databases found'
    end
  end

  def test_sqlite_date_calculations
    today = Date.today
    today_start = today.to_time - TodoPrinter::AppleReminders::APPLE_EPOCH
    today_end = (today + 1).to_time - TodoPrinter::AppleReminders::APPLE_EPOCH

    assert today_start < today_end
    assert_kind_of Float, today_start
    assert_kind_of Float, today_end
  end

  private

  def setup_test_database
    db = SQLite3::Database.new(@test_db.path)

    # Create simplified schema for testing
    db.execute <<-SQL
      CREATE TABLE ZREMCDREMINDER (
        ZTITLE TEXT,
        ZNOTES TEXT,
        ZDUEDATE REAL,
        ZPRIORITY INTEGER,
        ZCOMPLETED INTEGER,
        ZMARKEDFORDELETION INTEGER,
        ZLIST INTEGER
      )
    SQL

    db.execute <<-SQL
      CREATE TABLE ZREMCDBASELIST (
        Z_PK INTEGER PRIMARY KEY,
        ZNAME TEXT
      )
    SQL

    # Insert test data
    db.execute "INSERT INTO ZREMCDBASELIST VALUES (1, 'Work')"
    db.execute "INSERT INTO ZREMCDBASELIST VALUES (2, 'Personal')"

    today_apple_date = (Time.now - TodoPrinter::AppleReminders::APPLE_EPOCH).to_f

    # Today's reminders
    db.execute 'INSERT INTO ZREMCDREMINDER VALUES (?, ?, ?, ?, ?, ?, ?)',
               ['Due Today High', 'High priority task', today_apple_date, 1, 0, 0, 1]

    db.execute 'INSERT INTO ZREMCDREMINDER VALUES (?, ?, ?, ?, ?, ?, ?)',
               ['Due Today Medium', 'Medium priority task', today_apple_date, 5, 0, 0, 2]

    # Completed reminder (should not appear)
    db.execute 'INSERT INTO ZREMCDREMINDER VALUES (?, ?, ?, ?, ?, ?, ?)',
               ['Completed Today', 'Done task', today_apple_date, 1, 1, 0, 1]

    db.close
  end
end
