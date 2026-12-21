# Pinned to 0.9.4: 0.9.5 has bugs. Copied from homebrew-core 8fa32cc5b1.
# No bottle block: a bottle is the unpatched build. Bump `revision` when the patch changes, or brew keeps the old build.
# `patch :DATA` reads what scripts/install-herdr.sh appends after `__END__`: this file alone won't install.
class Herdr < Formula
  desc "Agent multiplexer that lives in your terminal"
  homepage "https://herdr.dev"
  url "https://github.com/herdrdev/herdr/archive/refs/tags/v0.9.4.tar.gz"
  sha256 "ef44377e496ef674e72ce4084bb9cc5f0f52601a5688fa1708b4414fc88cb0b7"
  license "Apache-2.0"
  revision 1

  depends_on "rust" => :build
  depends_on "zig@0.16" => :build

  deny_network_access!

  patch :DATA

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
    cd "vendor/libghostty-vt" do
      system "zig", "build", "--fetch=all"
    end
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"herdr", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/herdr --version")
  end
end
