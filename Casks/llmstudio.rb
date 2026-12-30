cask "llmstudio" do
  version "0.5.2-dev"
  sha256 "e4d797f4a8f4f3142fe1d9b88a4fffd743a5b4bec30c2aa828cc81eeef201799"

  url "https://github.com/allengeer/llmstudio/releases/download/v#{version}/LLM-Studio-#{version}-arm64.pkg"
  name "LLM Studio"
  desc "Chat, code and run agents with local language models"
  homepage "https://github.com/allengeer/llmstudio"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  # Homebrew resolves dependencies before running preflight. Avoid installing a
  # dependency for a blocked Studio install, and preserve standalone services.
  studio_apps = ["LLM Coding Studio.app", "LLM Studio.app", "LLM Studio Setup.app"]
  app_dirs = ["/Applications", "#{Dir.home}/Applications"]
  studio_markers = app_dirs.product(studio_apps).map { |dir, app| "#{dir}/#{app}" }
  studio_markers += %w[
    /var/db/receipts/codes.lonestar.llmstudio.installer.plist
    /var/db/receipts/local.llm.codingstudio.installer.plist
  ]
  pipeline_markers = app_dirs.map { |dir| "#{dir}/GPUPipelineDesktop.app" }
  pipeline_markers += [
    "#{Dir.home}/Library/LaunchAgents/com.gpupipeline.service.plist",
    "/var/db/receipts/com.gpupipeline.installer.plist",
    "/opt/homebrew/bin/gpu-pipeline",
    "/usr/local/bin/gpu-pipeline",
    "#{Dir.home}/.local/bin/gpu-pipeline",
  ]
  managed = File.directory?("#{HOMEBREW_PREFIX}/Caskroom/llmstudio/.metadata")
  pipeline_managed = File.directory?("#{HOMEBREW_PREFIX}/Caskroom/gpu-pipeline/.metadata")
  if (managed || studio_markers.none? { |path| File.exist?(path) }) &&
     (pipeline_managed || pipeline_markers.none? { |path| File.exist?(path) })
    depends_on cask: "allengeer/brews/gpu-pipeline"
  end

  preflight_steps do
    run "/bin/sh", args: ["-c", <<~'SH']
      stop_install() {
        echo "LLM Studio already exists ($1). Use its original installer to update it. Homebrew will not replace it." >&2
        exit 1
      }
      for dir in /Applications "$HOME/Applications"; do
        for name in "LLM Coding Studio.app" "LLM Studio.app" "LLM Studio Setup.app"; do
          marker="$dir/$name"
          if [ -e "$marker" ] || [ -L "$marker" ]; then stop_install "$marker"; fi
        done
      done
      for id in codes.lonestar.llmstudio.installer local.llm.codingstudio.installer; do
        if /usr/sbin/pkgutil --pkg-info "$id" >/dev/null 2>&1; then stop_install "receipt $id"; fi
      done
    SH
  end

  pkg "LLM-Studio-#{version}-arm64.pkg"

  uninstall quit:    ["codes.lonestar.llmstudio", "codes.lonestar.llmstudio.setup"],
            pkgutil: "codes.lonestar.llmstudio.installer"
end
