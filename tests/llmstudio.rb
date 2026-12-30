# Evaluate the cask's dependency choices against a fake filesystem, then run
# its actual preflight shell code against temporary directories and receipts.
require "tmpdir"
require "open3"

HOMEBREW_PREFIX = "/opt/homebrew"

class Fixture
  attr_reader :pipeline, :script

  def initialize(paths)
    @paths = paths
    source = File.read(File.expand_path("../Casks/llmstudio.rb", __dir__))
    source = source.gsub(/File\.(exist|directory)\?/, "@paths.include?")
    instance_eval(source, "Casks/llmstudio.rb")
  end

  def cask(_name, &block)
    instance_eval(&block)
  end

  def depends_on(options)
    @pipeline = options[:cask] if options.key?(:cask)
  end

  def preflight_steps(&block)
    instance_eval(&block)
  end

  def run(_command, args:)
    @script = args.last
  end

  %i[version sha256 url name desc homepage pkg uninstall].each do |stanza|
    define_method(stanza) { |*_args| "fixture" }
  end
end

dep = "allengeer/brews/gpu-pipeline"
app = "/Applications/LLM Coding Studio.app"
gpu = "/Applications/GPUPipelineDesktop.app"
receipt = "/var/db/receipts/local.llm.codingstudio.installer.plist"
managed = "#{HOMEBREW_PREFIX}/Caskroom"
[
  [[], dep],
  [[app], nil],
  [[receipt], nil],
  [["#{Dir.home}/Applications/LLM Studio.app"], nil],
  [[gpu], nil],
  [["/var/db/receipts/com.gpupipeline.installer.plist"], nil],
  [["#{Dir.home}/Library/LaunchAgents/com.gpupipeline.service.plist"], nil],
  [["#{Dir.home}/Library/Application Support/LLM Coding Studio/settings.json"], dep],
  [[app, gpu, "#{managed}/llmstudio/.metadata", "#{managed}/gpu-pipeline/.metadata"], dep],
].each do |paths, expected|
  raise "Unexpected dependency for #{paths}" unless Fixture.new(paths).pipeline == expected
end

Dir.mktmpdir do |tmp|
  shell = Fixture.new([]).script
  shell = shell.sub("in /Applications ", 'in "$HOME/system" ')
  shell = shell.sub("/usr/sbin/pkgutil", 'mock_receipt')
  shell = 'mock_receipt() { [ "$2" = "$RECEIPT" ]; }' + "\n" + shell
  Dir.mkdir("#{tmp}/Applications")
  Dir.mkdir("#{tmp}/system")
  ["", "system/LLM Coding Studio.app", "Applications/LLM Studio Setup.app",
   "local.llm.codingstudio.installer", "codes.lonestar.llmstudio.installer"].each do |marker|
    path = File.join(tmp, marker)
    Dir.mkdir(path) if marker.end_with?(".app")
    _, err, status = Open3.capture3({"HOME"=>tmp, "RECEIPT"=>marker}, "/bin/sh", "-c", shell)
    raise "Unexpected preflight for #{marker}: #{err}" unless status.success? == marker.empty?
    Dir.rmdir(path) if marker.end_with?(".app")
  end
end
puts "Dependency and duplicate checks passed"
