cask "stagehand" do
  version "0.1.0"
  sha256 "92e32727710c718d1fba0e8874cf64c7cb8e1f2b78f3ea29b52e0e0019fee506"

  url "https://github.com/sheatsley/stagehand/releases/download/v#{version}/Stagehand-#{version}.zip"
  name "Stagehand"
  desc "Menu bar app that reconnects Sidecar and restores Stage Manager stages"
  homepage "https://github.com/sheatsley/stagehand"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Stagehand.app"

  uninstall quit: "me.sheatsley.stagehand"

  zap trash: [
    "~/Library/Application Support/Stagehand",
    "~/Library/Preferences/me.sheatsley.stagehand.plist",
  ]

  caveats <<~EOS
    Stagehand is not notarized, so macOS will block it the first time it opens.
    Allow it under System Settings → Privacy & Security → Open Anyway.
  EOS
end
