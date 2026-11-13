cask "stagehand" do
  version "0.2.0"
  sha256 "e4552e3835bcac165fa49d927367d6ffa69dc71c044524200ba59ccc129f155a"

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
    "~/Library/Logs/Stagehand",
    "~/Library/Preferences/me.sheatsley.stagehand.plist",
  ]

  caveats <<~EOS
    Stagehand is not notarized, so macOS will block it the first time it opens.
    Allow it under System Settings → Privacy & Security → Open Anyway.
  EOS
end
