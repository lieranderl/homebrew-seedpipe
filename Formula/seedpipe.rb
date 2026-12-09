# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "0.6.1"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v0.6.1/seedpipe-0.6.1-macos-universal.tar.gz"
    sha256 "5fc4b2f17a24315fb86f4d04b59d6ce399a47200f2dc46d2c1314d568d69fcd4"
  end

  on_linux do
    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.6.1/seedpipe-0.6.1-linux-x86_64.tar.gz"
      sha256 "6743558bfc1ec52ea1449835245e9e746827bc4d49503860c2b12dad39e48024"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.6.1/seedpipe-0.6.1-linux-aarch64.tar.gz"
      sha256 "4dd108f64f7e9c6f109248bf0060607093a96bda29f8a9fc9514467e710227e8"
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
