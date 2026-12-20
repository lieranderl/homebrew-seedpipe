# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "1.4.0"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v1.4.0/seedpipe-1.4.0-macos-universal.tar.gz"
    sha256 "2f408fa7dd97fac0a4eaefd36654e9b9daf9baacef05d249f7ed636781d1e125"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.4.0/seedpipe-1.4.0-linux-x86_64.tar.gz"
      sha256 "8aa06869c0c6542ea78ca7b7bcae79821c1ee41686287fc0dcbca8fb49590e25"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.4.0/seedpipe-1.4.0-linux-aarch64.tar.gz"
      sha256 "b5667195d8704683383e7e57b99203387852ab1def8b4692c3bd5f01dab0c257"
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
