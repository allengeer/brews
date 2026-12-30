# Run with brew ruby test/preflight.rb. Only the preflight shell code is executed.
require "cask/cask_loader"
require "open3"
require "tmpdir"

source = File.read(File.expand_path("../Casks/gpu-pipeline.rb", __dir__))
cask = Cask::CaskLoader::FromContentLoader.new(source).load(config: nil)
guard = cask.artifacts.find { |a| a.is_a?(Cask::Artifact::PreflightSteps) }
script = guard.steps.first.fetch("args").last

Dir.mktmpdir do |dir|
  root = Pathname(dir)
  script = script.sub("in /Applications/", 'in "$HOME/system/Applications/"')
                 .sub("/usr/sbin/pkgutil", "pkgutil")
  bin = root/"bin"
  bin.mkpath
  (bin/"pkgutil").write("#!/bin/sh\nexit \"$RECEIPT_STATUS\"\n")
  (bin/"pkgutil").chmod(0755)
  check = lambda do |receipt, expected|
    env = { "HOME" => dir, "PATH" => bin.to_s, "RECEIPT_STATUS" => receipt.to_s }
    output, status = Open3.capture2e(env, "/bin/sh", "-c", script)
    if expected
      raise "Expected block for #{expected}: #{output}" unless status.exitstatus == 1 && output.include?(expected)
    else
      raise output unless status.success?
    end
  end
  check.call(1, nil)
  (root/"Library/Application Support/GPU Pipeline/service-venv").mkpath
  check.call(1, nil)
  check.call(0, "com.gpupipeline.installer")
  %w[system/Applications/GPUPipelineDesktop.app Applications/GPUPipelineDesktop.app
     Library/LaunchAgents/com.gpupipeline.service.plist bin/gpu-pipeline].each do |name|
    file = root/name
    file.dirname.mkpath
    file.write("")
    file.chmod(0755)
    check.call(1, name)
    file.unlink
  end
end
puts "All seven preflight scenarios passed."
