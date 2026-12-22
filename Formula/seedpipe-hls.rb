class SeedpipeHls < Formula
  desc "Stream media from BitTorrent torrents with desktop HLS playback"
  homepage "https://github.com/lieranderl/seedpipe"
  version "1.5.0"
  license "Apache-2.0"

  depends_on "glib"
  depends_on "gstreamer"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v1.5.0/seedpipe-1.5.0-macos-universal-hls.tar.gz"
    sha256 "ca169ee3c3a49d0626f64d8bce75bcbcad8b7d9508d916be821a7f775802baa8"

    depends_on "gettext"
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.5.0/seedpipe-1.5.0-linux-x86_64-hls.tar.gz"
      sha256 "c414b4dcb4fb24c9ed3baef17879bf76ae7a2d93292026822d6da6c7c4b51388"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.5.0/seedpipe-1.5.0-linux-aarch64-hls.tar.gz"
      sha256 "26edb6d136459f68b4f979c6da55b6fb7cd061adde213d91a131db833ecb1d6e"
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
