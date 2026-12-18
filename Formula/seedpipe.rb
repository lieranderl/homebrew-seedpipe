# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "1.3.0"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v1.3.0/seedpipe-1.3.0-macos-universal.tar.gz"
    sha256 "ed22354ed0a7fff988314f2f73322e99899a73d866bf07b58b5f221cc8e9a6b4"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.3.0/seedpipe-1.3.0-linux-x86_64.tar.gz"
      sha256 "fd4df8114d0f8d28be3cdba50e14b68d514afd7313f0dbe996d15da2ffb651cc"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.3.0/seedpipe-1.3.0-linux-aarch64.tar.gz"
      sha256 "8cccc5817b5dc72e5932e364bb6baa50c99a37952959c00a2c5f6ae48b0c4382"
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
