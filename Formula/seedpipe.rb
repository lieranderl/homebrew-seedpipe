# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "0.3.1"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v0.3.1/seedpipe-0.3.1-macos-universal.tar.gz"
    sha256 "97a3e923d543f717f91fef0f145239ffdbd5abec8390f76766c122d100a3d08a"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.3.1/seedpipe-0.3.1-linux-x86_64.tar.gz"
      sha256 "ffba2b81fe60d086c5bff5e83955d00a14f8801c4c0ad1c3bbd49ef7744043a1"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.3.1/seedpipe-0.3.1-linux-aarch64.tar.gz"
      sha256 "af67d88dbba720431a08f9276207b5e497c109cee3820c372f3328985b111cc9"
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
