class Gtok < Formula
  desc "Inject GPG-encrypted Keychain tokens into a single command"
  homepage "https://github.com/sheatsley/gtok"
  url "https://github.com/sheatsley/gtok/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "d8a2071317be852f44f3703e18e41f8ae61e87d201a7c7b651f924036047c554"
  license "MIT"

  depends_on arch: :arm64
  depends_on "gnupg"
  depends_on macos: :ventura

  def install
    system "scripts/build.sh", "--disable-sandbox"
    bin.install ".build/release/gtok"
  end

  test do
    assert_equal "gtok #{version}", shell_output("#{bin}/gtok --version").strip
    assert_match "(runtime)", shell_output("codesign --display --verbose #{bin}/gtok 2>&1")
  end
end
