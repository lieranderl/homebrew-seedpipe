# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "1.5.0"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v1.5.0/seedpipe-1.5.0-macos-universal.tar.gz"
    sha256 "4649a8070c658dadf20e673c460ec0b91ef166dca7fd6a5ea05604999158c450"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.5.0/seedpipe-1.5.0-linux-x86_64.tar.gz"
      sha256 "f34c0bd45cc369d4c8bfa346df410164e4fda20304867a2c03018ecd19a7f1c5"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.5.0/seedpipe-1.5.0-linux-aarch64.tar.gz"
      sha256 "71f3fc2b67c03884fbd4c23d0e40442050e122ca413c91194162dd1382ec4d5e"
    end
  end

  def install
    bin.install "seedpipe"
    doc.install "README.md", "LICENSE", "NOTICE", "THIRD-PARTY-LICENSES.txt"
  end

  # `brew services start seedpipe`: the daemon under launchd or systemd, with
  # state in the platform's per-user directory. Set SEEDPIPE_TOKEN in the
  # service environment before turning on network control.
  service do
    run [opt_bin/"seedpipe", "serve"]
    keep_alive true
    log_path var/"log/seedpipe.log"
    error_log_path var/"log/seedpipe.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/seedpipe --version")
    assert_match "BitTorrent", shell_output("#{bin}/seedpipe --help")
  end
end
