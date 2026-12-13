# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "1.0.1"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v1.0.1/seedpipe-1.0.1-macos-universal.tar.gz"
    sha256 "b16bef1aeca4d14ce536602d2a77ce11beb652f421f8f48dcb95dd79066b546f"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.0.1/seedpipe-1.0.1-linux-x86_64.tar.gz"
      sha256 "47ac655ab2bda4ffb16ca5e60fb260cf57ca6e052ebe0d87c7114b4c338d8cfb"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.0.1/seedpipe-1.0.1-linux-aarch64.tar.gz"
      sha256 "0f8cbf56dea1171e852956e6dcfde69dbf196de51811a1ad6a7f771002070590"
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
