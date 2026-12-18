cask "ledgerdemain" do
  version "0.4.0"
  sha256 "dbe2f62974b5245ef26e0b985d9050f495f9687834bad74801d649eb75ea6f4d"

  url "https://github.com/sheatsley/ledgerdemain/releases/download/v#{version}/Ledgerdemain-#{version}.zip"
  name "Ledgerdemain"
  desc "Menu bar app that syncs GitHub and Gitea issues waiting on you to Reminders"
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
