# EdgeTX Companion for Apple silicon, built by .github/workflows/build.yml
# and published as a release of this tap:
#
#   brew tap jlab13/edgetx
#   brew install --cask jlab13/edgetx/edgetx-companion
#
# The workflow sets version and sha256 on each release.
#
# The app is signed ad hoc, not notarized (no paid Apple Developer account),
# so Gatekeeper would refuse to open it; postflight clears the quarantine flag
# that the download put on it.
cask "edgetx-companion" do
  version "3.1.0-262401d"
  sha256 "d9a26213e9297d5385e543e881f2d6ff40e675498dfcbb0d9b9e4b58b0a2c421"

  url "https://github.com/jlab13/homebrew-edgetx/releases/download/v#{version}/edgetx-companion-#{version}-arm64.dmg"
  name "EdgeTX Companion"
  desc "Model and settings editor and radio simulator for EdgeTX"
  homepage "https://github.com/jlab13/homebrew-edgetx"

  depends_on arch: :arm64
  depends_on macos: :monterey

  app "EdgeTX Companion #{version.major_minor}.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args:           ["-dr", "com.apple.quarantine", "{{appdir}}/EdgeTX Companion #{version.major_minor}.app"],
        writable_paths: ["EdgeTX Companion #{version.major_minor}.app"],
        writable_base:  :appdir
  end

  uninstall quit: "org.edgetx.companion"

  zap trash: [
    "~/Library/Preferences/com.edgetx.Companion #{version.major_minor}.plist",
    "~/Library/Preferences/org.edgetx.companion.plist",
  ]
end
