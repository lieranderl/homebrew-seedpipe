# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "1.5.2"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v1.5.2/seedpipe-1.5.2-macos-universal.tar.gz"
    sha256 "c19b57265c9270e09dbc5d76b3e9435c485cbe15018322e971c4c84a473b74a9"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.5.2/seedpipe-1.5.2-linux-x86_64.tar.gz"
      sha256 "2aafd872a859dddaee2f4e5cff50cd3644d63ca91e64aba62b638084b11f79f5"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.5.2/seedpipe-1.5.2-linux-aarch64.tar.gz"
      sha256 "fffe881d23478d104a7876001d2c4ccfe168ce0afc20bac7ab5c8002e3b5af36"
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
