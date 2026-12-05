# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "0.2.0"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v0.2.0/seedpipe-0.2.0-macos-universal.tar.gz"
    sha256 "2c23151a95ff3b76f280be242cd5a3d9d467f2ad2337ce91524a23c16478a64c"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.2.0/seedpipe-0.2.0-linux-x86_64.tar.gz"
      sha256 "3c7538df60c761c816c75c555a4d01c72854e22f4421dd0a33f6d6f4e7a6d394"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.2.0/seedpipe-0.2.0-linux-aarch64.tar.gz"
      sha256 "a4747ff647d2fe6d108ba3fb3676cef658f772da5dff31aba0f2b05877660a65"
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
