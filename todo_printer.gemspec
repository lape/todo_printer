# frozen_string_literal: true

require_relative 'lib/todo_printer/version'

Gem::Specification.new do |spec|
  spec.name = 'todo_printer'
  spec.version = TodoPrinter::VERSION
  spec.authors = ['Lars Peters']
  spec.email = ['lp@itpeters.com']

  spec.summary = 'Print TODO items to ESC/POS thermal printers'
  spec.description = 'A Ruby gem for printing TODO items to ESC/POS thermal printers with Apple Reminders integration'
  spec.homepage = 'https://github.com/lape/todo_printer'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 2.7.0'

  spec.metadata['homepage_uri'] = spec.homepage
  spec.metadata['source_code_uri'] = spec.homepage
  spec.metadata['changelog_uri'] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  spec.files = Dir.chdir(__dir__) do
    `git ls-files -z`.split("\x0").reject do |f|
      (File.expand_path(f) == __FILE__) ||
        f.start_with?(*%w[bin/ test/ spec/ features/ .git .circleci appveyor Gemfile])
    end
  end
  spec.bindir = 'bin'
  spec.executables = spec.files.grep(%r{\Abin/}) { |f| File.basename(f) }
  spec.require_paths = ['lib']

  spec.add_dependency 'base64', '~> 0.2'
  spec.add_dependency 'sqlite3', '~> 1.4'

  spec.metadata['rubygems_mfa_required'] = 'true'
end
