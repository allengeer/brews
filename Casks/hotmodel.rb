cask "hotmodel" do
  version "1.0.1"
  sha256 "64d9b7cd4da4f08f05652f5486a0dcaa8419283cbbff6740d0aeb10abda3c4db"

  url "https://github.com/allengeer/hotmodel/releases/download/v#{version}/HotModel.pkg"
  name "HotModel"
  desc "Manage local model downloads, updates and storage from the menu bar"
  homepage "https://github.com/allengeer/hotmodel"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  preflight_steps do
    run "/bin/sh", args: ["-c", <<~'SH']
      stop_install() {
        echo "HotModel already exists ($1). Update it using the original installer or remove it before installing with Homebrew." >&2
        exit 1
      }

      for app in /Applications/HotModel.app "$HOME/Applications/HotModel.app"; do
        if [ -e "$app" ] || [ -L "$app" ]; then stop_install "$app"; fi
      done
      if /usr/sbin/pkgutil --pkg-info codes.lonestar.hotmodel.pkg >/dev/null 2>&1; then
        stop_install "macOS package receipt codes.lonestar.hotmodel.pkg"
      fi
    SH
  end

  pkg "HotModel.pkg"

  uninstall quit:    "codes.lonestar.hotmodel",
            pkgutil: "codes.lonestar.hotmodel.pkg"
end
