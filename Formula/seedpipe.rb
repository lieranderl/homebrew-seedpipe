# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "1.0.0"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v1.0.0/seedpipe-1.0.0-macos-universal.tar.gz"
    sha256 "8f9a37fcc2d0c1f364ba948de5ab186dfe8e208bf3a8bebd21eaee4a82fedeb1"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.0.0/seedpipe-1.0.0-linux-x86_64.tar.gz"
      sha256 "89f8b39ce1dad76c550bb711f255e7af762d3accecf72c11983fa1e930e30196"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.0.0/seedpipe-1.0.0-linux-aarch64.tar.gz"
      sha256 "65f3bf917481c414a980c4bf0ffc79a5425e38e8f0a03e19edcb08a34e10861c"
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
