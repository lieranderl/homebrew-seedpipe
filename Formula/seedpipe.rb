# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "0.5.2"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v0.5.2/seedpipe-0.5.2-macos-universal.tar.gz"
    sha256 "0753f775a92df2681a7a720aff0776be355708a06ac5c3ca21f9955198f7ff1b"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.5.2/seedpipe-0.5.2-linux-x86_64.tar.gz"
      sha256 "d1344281c9d2bffadb6586deba80046a1af132d328ef55ce4432cb2a6737b5b2"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.5.2/seedpipe-0.5.2-linux-aarch64.tar.gz"
      sha256 "5e0b82c2cba359daebf91b9e034813c730f07551d5452af6c21135322eea12a0"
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
