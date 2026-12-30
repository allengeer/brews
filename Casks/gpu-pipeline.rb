cask "gpu-pipeline" do
  version "0.4.0"
  sha256 "72c03a1146ba7ef4163dddf1da31ea6d6fc8991601c2fbb251e0d0c0ec72a6a8"

  url "https://github.com/allengeer/gpupipeline/releases/download/v#{version}/GPU-Pipeline-macos-arm64.pkg"
  name "GPU Pipeline"
  desc "Local inference scheduler for Apple Silicon"
  homepage "https://github.com/allengeer/gpupipeline"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  preflight_steps do
    run "/bin/sh", args: ["-c", <<~'SH']
      stop_install() {
        echo "GPU Pipeline detected at $1. Use the original installer to update it or remove it before installing with Homebrew." >&2
        exit 1
      }

      for marker in /Applications/GPUPipelineDesktop.app \
                    "$HOME/Applications/GPUPipelineDesktop.app" \
                    "$HOME/Library/LaunchAgents/com.gpupipeline.service.plist"; do
        if [ -e "$marker" ]; then stop_install "$marker"; fi
      done
      if cli=$(command -v gpu-pipeline); then stop_install "$cli"; fi
      if /usr/sbin/pkgutil --pkg-info com.gpupipeline.installer >/dev/null 2>&1; then
        stop_install "macOS package receipt com.gpupipeline.installer"
      fi
    SH
  end

  pkg "GPU-Pipeline-macos-arm64.pkg"

  uninstall launchctl: [
              "com.gpupipeline.desktop-login",
              "com.gpupipeline.service",
              "com.gpupipeline.widget-bridge",
            ],
            pkgutil:   "com.gpupipeline.installer",
            delete:    [
              "~/Library/LaunchAgents/com.gpupipeline.desktop-login.plist",
              "~/Library/LaunchAgents/com.gpupipeline.service.plist",
              "~/Library/LaunchAgents/com.gpupipeline.widget-bridge.plist",
            ]

  caveats "Models and inference runtimes must be configured separately."
end
