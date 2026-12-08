class SeedpipeHls < Formula
  desc "Stream media from BitTorrent torrents with desktop HLS playback"
  homepage "https://github.com/lieranderl/seedpipe"
  version "0.6.0"
  license "Apache-2.0"

  depends_on "glib"
  depends_on "gstreamer"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v0.6.0/seedpipe-0.6.0-macos-universal-hls.tar.gz"
    sha256 "c8e8dc84c2f8b31cd00972f351c482c01268ecefde927a9f73eb2a4855b2e064"

    depends_on "gettext"
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.6.0/seedpipe-0.6.0-linux-x86_64-hls.tar.gz"
      sha256 "ba61ef102a142b7b11bd3feffac1c38f70744002918070f8a7772ef2408f32a9"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v0.6.0/seedpipe-0.6.0-linux-aarch64-hls.tar.gz"
      sha256 "7e8414b3d5ce599507656f04daeed7e3a9ba473249bc0c4d19a3faa688c17600"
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
