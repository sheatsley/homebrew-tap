class Stagehand < Formula
  desc "Menu bar app that reconnects Sidecar and restores Stage Manager stages"
  homepage "https://github.com/sheatsley/stagehand"
  url "https://github.com/sheatsley/stagehand/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "a18f939b6d8a4dfd6aef645fb869f6b737794ae9921b3fcc00ff84210cbd7927"
  license "MIT"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  def install
    ENV["STAGEHAND_VERSION"] = version.to_s
    ENV["STAGEHAND_COMMIT"] = "v#{version}"
    ENV["SWIFT_BUILD_FLAGS"] = "--disable-sandbox"
    system "scripts/build.sh"
    prefix.install "build/Stagehand.app"
  end

  def caveats
    <<~EOS
      Stagehand.app was built and installed to:
        #{opt_prefix}/Stagehand.app

      To make it show up in Spotlight and Launchpad, link it into ~/Applications:
        ln -sf #{opt_prefix}/Stagehand.app ~/Applications/Stagehand.app
    EOS
  end

  test do
    assert_path_exists prefix/"Stagehand.app/Contents/MacOS/Stagehand"
  end
end
