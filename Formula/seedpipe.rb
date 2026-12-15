# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "1.1.0"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v1.1.0/seedpipe-1.1.0-macos-universal.tar.gz"
    sha256 "2540c7c000941bc5889d83c7d12aa99209a34f1ea4eaf6590c58de3fe337dee1"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.1.0/seedpipe-1.1.0-linux-x86_64.tar.gz"
      sha256 "60cfd6da3fd5996a96d83c64828ff2bddc74ff6a2f140032185e59494f1d6f1a"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.1.0/seedpipe-1.1.0-linux-aarch64.tar.gz"
      sha256 "26c9f9f0cff01436397372a80646bc752370d191dee50e5816261037dc033fd3"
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
