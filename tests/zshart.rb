# Run with brew ruby tests/zshart.rb. Parse the hook without changing startup files.
require "cask/cask_loader"

source = File.read(File.expand_path("../Casks/zshart.rb", __dir__))
cask = Cask::CaskLoader::FromContentLoader.new(source).load(config: nil)
steps = cask.artifacts.grep(Cask::Artifact::PostflightSteps).fetch(0).steps
raise "Unexpected install steps" unless steps.length == 1
step = steps.first
raise "Wrong launcher" unless step.dig("command", "path") == "#{HOMEBREW_PREFIX}/bin/zshart"
raise "Unexpected arguments" unless step["args"] == ["init", "--brew", "#{Dir.home}/.zshrc"]
raise "Unexpected privilege" if step["sudo"] || step["network_access"]
raise "Unexpected permissions" unless step["writable_paths"] == [{ "base" => "home", "path" => ".zshrc" }]
puts "Zshart install hook verified"
