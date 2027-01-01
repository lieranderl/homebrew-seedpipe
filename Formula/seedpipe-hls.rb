# The former HLS package. seedpipe carries the HLS worker itself now, so this
# is the same archive under the old names, with GStreamer. It does not depend on
# seedpipe: Homebrew trusts a tap's formulae one by one, and an upgrade would
# fail for everyone who only ever installed this one.
class SeedpipeHls < Formula
  desc "Former HLS package: seedpipe together with GStreamer"
  homepage "https://github.com/lieranderl/seedpipe"
  version "1.11.0"
  license "Apache-2.0"

  depends_on "glib"
  depends_on "gstreamer"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v1.11.0/seedpipe-1.11.0-macos-universal.tar.gz"
    sha256 "d41a712715a491aac801de9a74e0fcee53a67b92c2bd489c2f6374048df546ec"

    depends_on "gettext"
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.11.0/seedpipe-1.11.0-linux-x86_64.tar.gz"
      sha256 "a5a53f37cdc5d3ef9d956d37d6059445e0998b30cc5db40c6f5a92a874056153"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.11.0/seedpipe-1.11.0-linux-aarch64.tar.gz"
      sha256 "9e4c8af499aa34755eaf12765a8c7d725cd10608f31f4bbc0ef07c5bb5e4c3f5"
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

  def caveats
    <<~EOS
      seedpipe now includes HLS, and seedpipe-hls will be removed in a later
      release. To switch, keep GStreamer and drop this package:
        brew install gstreamer lieranderl/seedpipe/seedpipe
        brew uninstall seedpipe-hls
      If seedpipe-hls runs as a service, point it at seedpipe before that, with
      any other options you gave it:
        seedpipe service install -- --web-ui --web-hls
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/seedpipe-hls --version")
    system bin/"seedpipe-hls-worker", "--check"
  end
end
