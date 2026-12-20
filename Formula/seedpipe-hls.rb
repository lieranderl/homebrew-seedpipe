class SeedpipeHls < Formula
  desc "Stream media from BitTorrent torrents with desktop HLS playback"
  homepage "https://github.com/lieranderl/seedpipe"
  version "1.4.0"
  license "Apache-2.0"

  depends_on "glib"
  depends_on "gstreamer"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v1.4.0/seedpipe-1.4.0-macos-universal-hls.tar.gz"
    sha256 "d2c851b941609935574d5dc5d3ae811ee65a04faee746a792c093e0f071b5d21"

    depends_on "gettext"
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.4.0/seedpipe-1.4.0-linux-x86_64-hls.tar.gz"
      sha256 "c303f3a5d3972b1c870d89f839eb96a06c6da414d689ec9aa0a48baf43c31e8e"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.4.0/seedpipe-1.4.0-linux-aarch64-hls.tar.gz"
      sha256 "5298a8d3526270013e87955b01419baa5dc7e4bb51f49fdcd4ad7bd8df7e8599"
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
