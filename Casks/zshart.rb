cask "zshart" do
  version "0.1.0"
  sha256 "837ef2dcf4c8645d30c45df774d4677c83349c693cae73cead61bc3f61741c16"

  url "https://github.com/allengeer/zshart/releases/download/v#{version}/zshart.zip"
  name "Zshart"
  desc "Opt-in Zsh command recovery using local GPU Pipeline inference"
  homepage "https://github.com/allengeer/zshart"

  depends_on :macos

  artifact "zshart", target: "#{HOMEBREW_PREFIX}/share/zshart"

  caveats <<~EOS
    Requires a GPUPipeline Python environment and a running local v3 model.
    In a disposable interactive Zsh, set ZSHART_SOCKET to the absolute socket path.
    Then source "#{HOMEBREW_PREFIX}/share/zshart/zshart.zsh".
    No startup files are changed. Exit the shell to disable recovery.
  EOS
end
