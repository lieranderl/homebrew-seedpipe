# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "0.7.0"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v0.7.0/seedpipe-0.7.0-macos-universal.tar.gz"
    sha256 "18510747fbc6df463f196350312a781b6a9e464770b862a3a7d615d19b155fa7"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.7.0/seedpipe-0.7.0-linux-x86_64.tar.gz"
      sha256 "6fbf07554e6f683523bbaa560d0bf915dc53433cf3c1b47b09adcbc1cb4f459f"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.7.0/seedpipe-0.7.0-linux-aarch64.tar.gz"
      sha256 "b1e4b71e919b0d35c3c4836d84c8b6179debcff269ddf255a111fafa22bdd23e"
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
