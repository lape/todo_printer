# frozen_string_literal: true

require 'bundler/gem_tasks'
require 'rake/testtask'
require 'rubocop/rake_task'

Rake::TestTask.new(:test) do |t|
  t.libs << 'test'
  t.libs << 'lib'
  t.test_files = FileList['test/**/test_*.rb']
  t.verbose = true
end

RuboCop::RakeTask.new

task default: %i[test rubocop]

desc 'Run the application with test data'
task :run do
  system "ruby bin/todo_printer -t 'Test Todo' -d 'This is a test'"
end

desc 'Build and install the gem locally'
task :install_local do
  system 'gem build todo_printer.gemspec'
  system 'gem install todo_printer-*.gem'
end
