# Homebrew formula for seedpipe. A template: the release workflow renders it
# with .github/scripts/render-packaging.sh (version, URLs and SHA-256 sums from
# the release's SHA256SUMS) and, when configured, pushes it to the tap.
class Seedpipe < Formula
  desc "Stream media from BitTorrent v1 torrents over HTTP"
  homepage "https://github.com/lieranderl/seedpipe"
  version "1.10.1"
  license "Apache-2.0"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v1.10.1/seedpipe-1.10.1-macos-universal.tar.gz"
    sha256 "7728142ca4180c7a7d8ecff48831d7cac39f1913037473d70e8aa2c4d9ec7f68"
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.10.1/seedpipe-1.10.1-linux-x86_64.tar.gz"
      sha256 "8848d6f51b989343a459489a59f0f28e21d005aaba04fcbe9d5412af37afcab3"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.10.1/seedpipe-1.10.1-linux-aarch64.tar.gz"
      sha256 "6cad2cc00f82d67a8a2d7d3a97869b49c70fccd1627ca0da3250d6d3b55f3a99"
    end
  end

  # GStreamer is only for `serve --web-hls` and brings about 110 formulae, so
  # it is the user's to install (see caveats). opt_lib is a fixed path: the
  # worker finds GStreamer there whenever it is installed.
  def install
    worker = "seedpipe-hls-worker"
    gst_lib = Formula["gstreamer"].opt_lib
    glib_lib = Formula["glib"].opt_lib
    if OS.mac?
      # The release worker targets the upstream framework. Resolve its direct
      # dependencies from Homebrew and re-sign the modified executable.
      framework = "/Library/Frameworks/GStreamer.framework/Versions/1.0/lib"
      system "install_name_tool",
             "-rpath", "#{framework}/pkgconfig/../../lib", gst_lib,
             "-rpath", framework, glib_lib,
             "-add_rpath", Formula["gettext"].opt_lib, worker
      system "codesign", "--force", "--sign", "-", worker
    else
      system "patchelf", "--set-rpath", [gst_lib, glib_lib].join(":"), worker
    end

    bin.install "seedpipe"
    # The daemon looks in libexec too. In bin it would clash with the worker
    # that seedpipe-hls 1.5.2 and older link there.
    libexec.install worker
    doc.install "README.md", "HLS.md", "LICENSE", "NOTICE", "THIRD-PARTY-LICENSES.txt"
  end

  def caveats
    text = <<~EOS
      To play MKV files in a desktop browser, install GStreamer and turn on HLS:
        brew install gstreamer
        seedpipe serve --web-ui --web-hls
    EOS
    text += "This needs a system with glibc 2.39 or later.\n" if OS.linux?
    text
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
    assert_predicate libexec/"seedpipe-hls-worker", :executable?
  end
end
