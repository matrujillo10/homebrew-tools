class Siv < Formula
  desc "Verify system invariants across code, data and infrastructure"
  homepage "https://sivlang.com/"
  url "https://github.com/matrujillo10/siv/releases/download/v0.1.1/siv-0.1.1-aarch64-apple-darwin.zip"
  version "0.1.1"
  sha256 "c1592a20a100d1052a0d8468004626aac4f16c9a48ffec70ce0c88d92091ea24"
  license "Apache-2.0"
  depends_on :macos
  depends_on arch: :arm64

  def install
    require "digest"
    list = buildpath/"FILES.sha256"
    odie "Unexpected manifest" unless list.file? && !list.symlink? && Digest::SHA256.file(list).hexdigest == "014d46ea27760e5599cfc1663e0b49c07032282c9159d76c18434fe2bb2cccf2"
    entries = list.readlines(chomp: true).to_h do |row|
      digest, rel = row.split("  ", 2)
      [rel, digest]
    end
    odie "Unexpected entry count" unless entries.size == 110
    files = buildpath.glob("**/*", File::FNM_DOTMATCH).reject do |p|
      odie "Unexpected link" if p.symlink?
      p.directory? || %w[.brew_home/.bazelrc .brew_home/.gitignore].include?(p.relative_path_from(buildpath).to_s)
    end
    odie "Unexpected inventory" unless files.map { |p| p.relative_path_from(buildpath).to_s }.sort == (entries.keys + ["FILES.sha256"]).sort
    entries.each do |rel, expected|
      p = buildpath/rel
      odie "Unexpected bytes in #{rel}" unless p.file? && Digest::SHA256.file(p).hexdigest == expected
    end
    commands = %w[siv siv-extract-k8s siv-extract-scip siv-extract-sql]
    commands.each { |name| odie "Not executable" unless (buildpath/"bin"/name).executable? }
    libexec.install "BUILD.txt", "FILES.sha256", "INSTALL.md", "LICENSE", "bin", "share"
    # Keep LICENSE in the verified payload and expose it as Homebrew metadata.
    cp libexec/"LICENSE", prefix/"LICENSE"
    commands.each { |name| bin.install_symlink libexec/"bin"/name }
  end

  test do
    require "digest"
    [prefix/"LICENSE", libexec/"LICENSE"].each do |file|
      assert file.file? && !file.symlink?
      assert_equal "cfc7749b96f63bd31c3c42b5c471bf756814053e847c10f3eb003417bc523d30", Digest::SHA256.file(file).hexdigest
    end
    %w[siv siv-extract-sql siv-extract-k8s siv-extract-scip].each do |name|
      assert_equal "#{name} #{version}", shell_output("#{bin}/#{name} --version").strip
    end
    assert (libexec/"share/siv/stdlib/examples/data/siv/deps.toml").file?
    assert (libexec/"share/siv/no-io-in-tx/quickstart/siv/runtime.toml").file?
  end
end
