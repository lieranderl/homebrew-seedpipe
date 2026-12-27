# The former HLS package. seedpipe carries the HLS worker itself now, so this
# is the same archive under the old names, with GStreamer. It does not depend on
# seedpipe: Homebrew trusts a tap's formulae one by one, and an upgrade would
# fail for everyone who only ever installed this one.
class SeedpipeHls < Formula
  desc "Former HLS package: seedpipe together with GStreamer"
  homepage "https://github.com/lieranderl/seedpipe"
  version "1.7.0"
  license "Apache-2.0"

  depends_on "glib"
  depends_on "gstreamer"

  on_macos do
    url "https://github.com/lieranderl/seedpipe/releases/download/v1.7.0/seedpipe-1.7.0-macos-universal.tar.gz"
    sha256 "06febdff5b735f70484d4a5b598d224ffbc2343bc0b04d915df66c8a87666adf"

    depends_on "gettext"
  end

  on_linux do
    depends_on "patchelf" => :build

    on_intel do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.7.0/seedpipe-1.7.0-linux-x86_64.tar.gz"
      sha256 "a98c9a654257eaf7359f61725ca1ccd929fac4130d1ad00212f59795c86eed13"
    end
    on_arm do
      url "https://github.com/lieranderl/seedpipe/releases/download/v1.7.0/seedpipe-1.7.0-linux-aarch64.tar.gz"
      sha256 "18618bf1eb96abb37112979f674b82684c642f6638c19fe8f5b1357b08dfa365"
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
