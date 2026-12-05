# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "0.3.0"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v0.3.0/seedpipe-0.3.0-macos-universal.tar.gz"
    sha256 "f4c331cb094793ca73d8d205c412e2d639b2fcfe63fe35c84e9cc046b3ecc232"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.3.0/seedpipe-0.3.0-linux-x86_64.tar.gz"
      sha256 "507fb8ae5f8425a460d1bbfa996040f0846743d8e42717e0e4c5c3eb46a8b56e"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.3.0/seedpipe-0.3.0-linux-aarch64.tar.gz"
      sha256 "0b36708d6128b5a7941d51c39ca084a39c5075b8d845c0eb71d5a30884ac444a"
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
