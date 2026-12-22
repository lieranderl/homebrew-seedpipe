class SeedpipeHls < Formula
  desc "Stream media from BitTorrent torrents with desktop HLS playback"
  homepage "https://github.com/lieranderl/seedpipe"
  version "1.5.1"
  license "Apache-2.0"

  depends_on "glib"
  depends_on "gstreamer"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v1.5.1/seedpipe-1.5.1-macos-universal-hls.tar.gz"
    sha256 "7a7a2f7e9854353ca2503876910ca449a25bdc9fe7669c6a7061a1ebe5f76ab7"

    depends_on "gettext"
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.5.1/seedpipe-1.5.1-linux-x86_64-hls.tar.gz"
      sha256 "a3ab81766f34b09525c7395f7c610a0e52dc3fb51c558d0c814f826e321a00c0"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.5.1/seedpipe-1.5.1-linux-aarch64-hls.tar.gz"
      sha256 "f6fe918414b73cb3bcb8bdc069e22e1e721e0dee005134b24b131a09a5a2c08e"
    end
  end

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

    bin.install "seedpipe" => "seedpipe-hls"
    bin.install worker
    doc.install "README.md", "HLS.md", "LICENSE", "NOTICE", "THIRD-PARTY-LICENSES.txt"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/seedpipe-hls --version")
    system bin/"seedpipe-hls-worker", "--check"
  end
end
