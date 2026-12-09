class SeedpipeHls < Formula
  desc "Stream media from BitTorrent torrents with desktop HLS playback"
  homepage "https://github.com/lieranderl/seedpipe"
  version "0.6.1"
  license "Apache-2.0"

  depends_on "glib"
  depends_on "gstreamer"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v0.6.1/seedpipe-0.6.1-macos-universal-hls.tar.gz"
    sha256 "c3fd46d03332bc6aa4fa1a41d13a9f1ef4affd74a3bfaef889f5a0b870d8d04b"

    depends_on "gettext"
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.6.1/seedpipe-0.6.1-linux-x86_64-hls.tar.gz"
      sha256 "19744d2dc4e117bad00ece067d6890aa98154b5732816c7ea4c7de2d6dd581d0"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.6.1/seedpipe-0.6.1-linux-aarch64-hls.tar.gz"
      sha256 "299a9b706eaa77570bf520a45be42d10fff0cd0bb08bc098975e1c413ba04508"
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
