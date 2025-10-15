# frozen_string_literal: true

source 'https://rubygems.org'

# Specify your gem's dependencies in todo_printer.gemspec
gemspec

# Development dependencies
group :development do
  # Build tools
  gem 'rake', '~> 13.0'

  # Debugging
  gem 'pry', '~> 0.14'
  gem 'pry-byebug', '~> 3.10'

  # Code quality (already in gemspec but can override versions here if needed)
  gem 'rubocop', '~> 1.60'
  gem 'rubocop-performance', '~> 1.20'
end

# Test dependencies
group :test do
  gem 'minitest', '~> 5.20'
  gem 'minitest-stub_any_instance', '~> 1.0'
  gem 'simplecov', '~> 0.22'
end
