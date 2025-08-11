# frozen_string_literal: true

require_relative "lib/declarable/version"

Gem::Specification.new do |spec|
  spec.name = "declarable"
  spec.version = Declarable::VERSION
  spec.authors = ["Alexander Fokin"]
  spec.email = ["alexander.s.fokin@gmail.com"]

  spec.summary = "A simple, powerful library for declarative, reactive state management in any Ruby class."
  spec.description = "Declarable provides a DSL to define states, derived values, and actions. It helps separate state management from business logic, creating cleaner, more maintainable, and easily testable classes."
  spec.homepage = "https://github.com/alexander-s-fokin/declarable"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/alexander-s-fokin/declarable"
  spec.metadata["changelog_uri"] = "https://github.com/alexander-s-fokin/declarable/blob/main/CHANGELOG.md"
  spec.metadata["allowed_push_host"] = "https://rubygems.org"

  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ test/ spec/ features/ .git appveyor Gemfile])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_development_dependency "rspec", "~> 3.0"
end
