# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "1.5.1"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v1.5.1/seedpipe-1.5.1-macos-universal.tar.gz"
    sha256 "8d2f22fe73a17520726a35422ceb49d8306278fdc0cb59008977143526b18ff0"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.5.1/seedpipe-1.5.1-linux-x86_64.tar.gz"
      sha256 "984a0f09763db4b81300d94dcefcb01a68f2ba148b06a402cb97af7f83c7814b"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.5.1/seedpipe-1.5.1-linux-aarch64.tar.gz"
      sha256 "6a12dfa99ca63850af3c434c4330fc78969c32163b916241d7a9319d83e6dbf5"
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
