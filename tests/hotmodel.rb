# Run the cask's actual shell checks against a disposable filesystem.
require "tmpdir"
require "open3"

source = File.read(File.expand_path("../Casks/hotmodel.rb", __dir__))
script = source.split("<<~'SH']", 2).fetch(1).split(/^    SH$/, 2).first
Dir.mktmpdir do |root|
  system_app = File.join(root, "Applications/HotModel.app")
  home = File.join(root, "home")
  user_app = File.join(home, "Applications/HotModel.app")
  FileUtils.mkdir_p([File.dirname(system_app), File.dirname(user_app)])
  script = script.sub(" /Applications/HotModel.app", " \"#{system_app}\"")
                 .sub("/usr/sbin/pkgutil", "receipt")
  script = "receipt() { [ \"$1\" = --pkg-info ] && [ \"$2\" = codes.lonestar.hotmodel.pkg ] && [ \"$RECEIPT\" = yes ]; }\n" + script
  check = lambda do |allowed, receipt = "no"|
    _, err, status = Open3.capture3({ "HOME" => home, "RECEIPT" => receipt }, "/bin/sh", "-c", script)
    abort "Unexpected preflight result: #{status} #{err}" unless status.success? == allowed
    abort "Missing conflict explanation" unless allowed || err.include?("HotModel already exists")
  end
  check.call(true)
  check.call(false, "yes")
  Dir.mkdir(system_app)
  check.call(false)
  Dir.rmdir(system_app)
  Dir.mkdir(user_app)
  check.call(false)
  Dir.rmdir(user_app)
  File.symlink("missing", user_app)
  check.call(false)
end
puts "Five preflight cases passed"
