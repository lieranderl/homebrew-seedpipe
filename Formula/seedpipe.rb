# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "0.6.0"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v0.6.0/seedpipe-0.6.0-macos-universal.tar.gz"
    sha256 "8ac26c60e6561f21b5c4ca8c86d4a3163f9e3eefb8ae589922b9f6edf0875f56"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.6.0/seedpipe-0.6.0-linux-x86_64.tar.gz"
      sha256 "43c260ec34ba9c4846407d67c2c8f62b860a658bb8c3904db2452744f702badb"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.6.0/seedpipe-0.6.0-linux-aarch64.tar.gz"
      sha256 "1dcf84f995048eb7b2a534597e879326526f35c7d79832dcd446aa249b02a46f"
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
