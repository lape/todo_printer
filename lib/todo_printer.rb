# frozen_string_literal: true

require_relative 'todo_printer/version'
require_relative 'todo_printer/config'
require_relative 'todo_printer/printer'
require_relative 'todo_printer/apple_reminders'
require_relative 'todo_printer/cli'

module TodoPrinter
  class Error < StandardError; end
end
