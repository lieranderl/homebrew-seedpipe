# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "1.2.0"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v1.2.0/seedpipe-1.2.0-macos-universal.tar.gz"
    sha256 "2c8a334b540f247809917179ef68a357a0723048a1838bdea3178dff0a5ecaab"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.2.0/seedpipe-1.2.0-linux-x86_64.tar.gz"
      sha256 "08f4b0c940b5d30f14aaf6d1dd361113d2dfa9dd309854c27fb972c7fda8de55"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.2.0/seedpipe-1.2.0-linux-aarch64.tar.gz"
      sha256 "8fc275b1ab78323dd3f5b319b470d5c9922ea05bd3e6384f0d3f027b049dcbe4"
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
