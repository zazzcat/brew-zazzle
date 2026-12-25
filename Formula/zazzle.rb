# Homebrew formula for zazzle; written by release/formula.sh on each release.
class Zazzle < Formula
  desc "z* services behind one launcher: zazzle (and z), CI, bots and zazz scripts"
  homepage "https://github.com/zazzcat/z/tree/main/zazzle"
  url "https://icelander.net/downloads/zazzle/v3.0.0/zazzle-macos-universal.tar.gz"
  version "3.0.0"
  sha256 "b16b83321197f2d9542cc600322b69bd013ad0d26a2bc428053c1c8bfe1af48c"
  license "Unlicense"

  bottle do
    root_url "https://icelander.net/downloads/zazzle/v3.0.0"
    sha256 cellar: :any_skip_relocation, all: "4aecedfc6f522cfa1c28f9888d48a2892eb7b14a374cbfd37aed6f1385085d41"
  end

  depends_on :macos

  # Only the launcher is linked; the daemon stays in libexec/zazzle, and `zazzle TOOL` has it fetch the other tools.
  def install
    bin.install "bin/zazzle"
    (libexec/"zazzle").install "libexec/zazzle/daemon"
  end

  # Gives zazzle the short name z: an earlier z
  # of zazzle's own (also the retired zazzle-alpha formula's) is replaced, and none is made when another program has bin/z (or zoxide or
  # z.sh is installed, or /usr/local/bin/z exists) or HOMEBREW_PREFIX/etc/zazzle/no-z asks for none.
  post_install_steps do
    remove "bin/z", base: :homebrew_prefix, symlink_target_contains: "/opt/zazzle"
    unless_path_exists "etc/zazzle/no-z", base: :homebrew_prefix do
      unless_path_exists "bin/z", base: :homebrew_prefix do
        unless_path_exists "bin/zoxide", base: :homebrew_prefix do
          unless_path_exists "etc/profile.d/z.sh", base: :homebrew_prefix do
            unless_path_exists "/usr/local/bin/z" do
              symlink "bin/zazzle", "bin/z", source_base: :opt_prefix, target_base: :homebrew_prefix,
                                             overwrite: true, remove_on_uninstall: true
            end
          end
        end
      end
    end
  end

  # The daemon zazzle runs lives in ~/.zazzle/v1/daemon and follows this package by itself; say how to update without brew.
  def caveats
    <<~EOS
      Every tool runs through the launcher: zazzle TOOL ARGS (for example: zazzle daemon status).
      zazzle runs its daemon from ~/.zazzle/v1/daemon and switches to this version on its next request.
      To update without Homebrew: zazzle update (zazzle update auto on lets it update itself once a day).
      z is linked to zazzle unless another z was found. To keep z for something else:
        mkdir -p #{HOMEBREW_PREFIX}/etc/zazzle && touch #{HOMEBREW_PREFIX}/etc/zazzle/no-z && brew postinstall zazzle
    EOS
  end

  test do
    assert_match "zazzle", shell_output("#{bin}/zazzle version")
    assert_match "daemon", shell_output("#{bin}/zazzle daemon --version")
    assert_match "zazz", shell_output("#{bin}/zazzle code zazz help")
    assert_match "tools", shell_output("#{bin}/zazzle tools")
  end
end
