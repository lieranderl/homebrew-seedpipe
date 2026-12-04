# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "0.1.0"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v0.1.0/seedpipe-0.1.0-macos-universal.tar.gz"
    sha256 "f4f47162c4c9ca7de42d1d9f19d2b3d518bbaf4560488e00ce4df3a6ebd9f79f"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.1.0/seedpipe-0.1.0-linux-x86_64.tar.gz"
      sha256 "e136d5cf9074729d84df69bd808edb9f1ca639a3dd93fc91e15097ce5b065e2f"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.1.0/seedpipe-0.1.0-linux-aarch64.tar.gz"
      sha256 "47cbeaa0f1463ad15833a7dfd1af82c8e64c41522675d0e905677489ecee891d"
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
