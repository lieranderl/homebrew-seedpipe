# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "0.5.1"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v0.5.1/seedpipe-0.5.1-macos-universal.tar.gz"
    sha256 "a976bce26faf91290c415607525fd91cb3100a911c0c341e25e43b9117d0d6d0"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.5.1/seedpipe-0.5.1-linux-x86_64.tar.gz"
      sha256 "e073569224ff5c4bfb36547d63cc0b8315ae8142283ed5c8bb9724e7ec852dfe"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.5.1/seedpipe-0.5.1-linux-aarch64.tar.gz"
      sha256 "5c1124a8e66bc628dad852c8ceee5de481213cfeee485b99ec9e0c4e1a61a49d"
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
