# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "0.5.0"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v0.5.0/seedpipe-0.5.0-macos-universal.tar.gz"
    sha256 "3bdc53d228516769d033d85a07a6c28681fb7a5fc391504895d995c9beb48ccb"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.5.0/seedpipe-0.5.0-linux-x86_64.tar.gz"
      sha256 "075dd00dce812faff69f05088d4dd83fe2d883c96e38c2b1e1d1b302b46d0535"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.5.0/seedpipe-0.5.0-linux-aarch64.tar.gz"
      sha256 "b3010821d18f4e3ee210c0465c6952ab2cfde671017c4ac391ac6e66cf184a4f"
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
