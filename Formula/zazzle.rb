# Homebrew formula for zazzle; written by release/formula.sh on each release.
class Zazzle < Formula
  desc "Agent tools behind one launcher: zazzle (and z), a C# indexer and macOS fixers"
  homepage "https://github.com/zazzcat/zazzle"
  url "https://icelander.net/downloads/zazzle/v2.1.2/zazzle-macos-universal.tar.gz"
  version "2.1.2"
  sha256 "b93b8945f4113089d9624ec7aedf61c99705c127f3273a606d2551dd7955a113"
  license "Unlicense"

  bottle do
    root_url "https://icelander.net/downloads/zazzle/v2.1.2"
    sha256 cellar: :any_skip_relocation, all: "d2a9ec3d6f3d1acd9a322e017bf3ddfb82907e3f97659205820e23ed322f3c04"
  end

  depends_on :macos

  # Only the launcher is linked; the daemon stays in libexec/zazzle, and `zazzle TOOL` has it fetch the other tools.
  def install
    bin.install "bin/zazzle"
    (libexec/"zazzle").install "libexec/zazzle/daemon"
    (libexec/"indexer").install "libexec/indexer/csharp-indexer-arm64.gz", "libexec/indexer/csharp-indexer-x64.gz"
  end

  # Expands the C# indexer for this CPU into libexec/zazzle, then gives zazzle the short name z: an earlier z
  # of zazzle's own (also the retired zazzle-alpha formula's) is replaced, and none is made when another program has bin/z (or zoxide or
  # z.sh is installed, or /usr/local/bin/z exists) or HOMEBREW_PREFIX/etc/zazzle/no-z asks for none.
  post_install_steps do
    run "/bin/sh",
        args:           ["-c", 'set -e; a=x64; [ "$(uname -m)" = arm64 ] && a=arm64; gunzip -c "$1/csharp-indexer-$a.gz" > "$2.tmp"; chmod 755 "$2.tmp"; mv -f "$2.tmp" "$2"',
                         "sh", "{{libexec}}/indexer", "{{libexec}}/zazzle/csharp-indexer"],
        writable_paths: ["zazzle/csharp-indexer", "zazzle/csharp-indexer.tmp"],
        writable_base:  :libexec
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

  # A daemon started by an older version keeps answering until it is replaced; say how after every install.
  def caveats
    <<~EOS
      Every tool runs through the launcher: zazzle TOOL ARGS (for example: zazzle daemon restart).
      zazzle --version reports the running daemon's version. If it is older than 2.1.2, replace it with:
        zazzle daemon restart
      z is linked to zazzle unless another z was found. To keep z for something else:
        mkdir -p #{HOMEBREW_PREFIX}/etc/zazzle && touch #{HOMEBREW_PREFIX}/etc/zazzle/no-z && brew postinstall zazzle
    EOS
  end

  test do
    assert_match "zazzle", shell_output("#{bin}/zazzle version")
    assert_match "daemon", shell_output("#{bin}/zazzle daemon --version")
    assert_match "zazz", shell_output("#{bin}/zazzle code zazz help")
    assert_match "csharp-indexer", shell_output("#{bin}/zazzle code csharp-indexer --version")
    assert_match "tools", shell_output("#{bin}/zazzle tools")
  end
end
