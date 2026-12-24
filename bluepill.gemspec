# frozen_string_literal: true

require_relative "lib/bluepill/version"

Gem::Specification.new do |spec|
  spec.name = "bluepill"
  spec.version = Bluepill::Version
  spec.platform = Gem::Platform::RUBY
  spec.authors = ["Arya Asemanfar", "Erik Berlin", "Rohith Ravi", "Gary Tsang"]
  spec.email = ["entombedvirus@gmail.com"]
  spec.homepage = "https://github.com/bluepill-rb/bluepill"
  spec.summary = "A process monitor written in Ruby with stability and minimalism in mind."
  spec.description = <<~DESCRIPTION.tr("\n", " ").strip
    Bluepill keeps your daemons up while taking up as little resources as possible.
    After all you probably want the resources of your server to be used by whatever
    daemons you are running rather than the thing that's supposed to make sure they
    are brought back up, should they die or misbehave.
  DESCRIPTION
  spec.license = "MIT"

  spec.metadata = {
    "source_code_uri" => "https://github.com/bluepill-rb/bluepill",
    "changelog_uri" => "https://github.com/bluepill-rb/bluepill/blob/master/CHANGELOG.md",
    "bug_tracker_uri" => "https://github.com/bluepill-rb/bluepill/issues",
    "rubygems_mfa_required" => "true"
  }

  spec.required_ruby_version = ">= 3.2"

  # Ruby 4.0 stopped shipping logger as a default gem, so a bundle can load it
  # only when something in it depends on it
  spec.add_dependency "logger", ">= 1.5"

  # sig has the RBS signatures, and the standard libraries they use in manifest.yaml
  spec.executables = %w[bluepill bpsv]
  # The changelog is linked from the metadata instead, so the gem doesn't
  # grow with it
  spec.files = %w[LICENSE README.md sig/manifest.yaml] +
    spec.executables.collect { |f| "bin/#{f}" } + Dir["lib/**/*.rb"] + Dir["sig/**/*.rbs"]
  spec.require_paths = ["lib"]
end
