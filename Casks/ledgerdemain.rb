cask "ledgerdemain" do
  version "0.2.0"
  sha256 "318b9d739d0ba5906fc959ec40815cf0a6d6cd9e8e1cdfe7ee77ddc576309a4e"

  url "https://github.com/sheatsley/ledgerdemain/releases/download/v#{version}/Ledgerdemain-#{version}.zip"
  name "Ledgerdemain"
  desc "Menu bar app that syncs items waiting on you in project ledgers to Reminders"
  homepage "https://github.com/sheatsley/ledgerdemain"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Ledgerdemain.app"
  binary "#{appdir}/Ledgerdemain.app/Contents/MacOS/ledgerdemain"

  uninstall quit: "me.sheatsley.ledgerdemain"

  zap trash: [
    "~/.config/ledgerdemain",
    "~/.local/state/ledgerdemain",
    "~/Library/Logs/Ledgerdemain",
    "~/Library/Preferences/me.sheatsley.ledgerdemain.plist",
  ]

  caveats <<~EOS
    Ledgerdemain is not notarized, so macOS will block it the first time it opens.
    Allow it under System Settings → Privacy & Security → Open Anyway.
  EOS
end
