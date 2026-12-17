# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "1.2.1"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v1.2.1/seedpipe-1.2.1-macos-universal.tar.gz"
    sha256 "14897179ab34270e28f8fdb9ab343732e02cfd8b989da50f52daaf9c547aceb2"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.2.1/seedpipe-1.2.1-linux-x86_64.tar.gz"
      sha256 "d34abc651c9876e7df3baabccbec841dff294b1b2738198ff63a145f960c01b2"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.2.1/seedpipe-1.2.1-linux-aarch64.tar.gz"
      sha256 "4d03e15777688285b3a59dc93e3e3a9796af918440336d90af067ed6168163cf"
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
