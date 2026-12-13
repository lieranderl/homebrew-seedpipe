class SeedpipeHls < Formula
  desc "Stream media from BitTorrent torrents with desktop HLS playback"
  homepage "https://github.com/lieranderl/seedpipe"
  version "1.0.1"
  license "Apache-2.0"

  depends_on "glib"
  depends_on "gstreamer"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v1.0.1/seedpipe-1.0.1-macos-universal-hls.tar.gz"
    sha256 "ef4f2afef4a659ecf52003a9c0fcae9a61e5084696bf09b6496eb3d8287a0a50"

    depends_on "gettext"
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.0.1/seedpipe-1.0.1-linux-x86_64-hls.tar.gz"
      sha256 "80949524098470192d8c44a96501a9d7547d93f9e384fdfd53f7c822ab9fd14e"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.0.1/seedpipe-1.0.1-linux-aarch64-hls.tar.gz"
      sha256 "ac714187f388e965cfeb2383a509c62ff6195176b45955a1f76f08d5188fe40f"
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
