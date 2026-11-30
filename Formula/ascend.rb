class Ascend < Formula
  desc "AI red-team agent that tests AI apps and agents"
  homepage "https://docs.straiker.ai"
  url "https://registry.npmjs.org/@straiker-ai/ascend/-/ascend-0.1.0-beta.35.tgz"
  version "0.1.0-beta.35"
  sha256 "dff909ffce936fba0d37747f48da0b9187e2e437148dd552a2ae9f41f2314bac"
  license :cannot_represent

  depends_on :macos
  depends_on "node"

  def install
    # The wrapper finds this Mac's release files in its platform package (an optional dependency),
    # so install through npm rather than copying the wrapper alone. The first run sets itself up.
    system "npm", "install", *std_npm_args, "--include=optional"
    (bin/"ascend").write_env_script libexec/"bin/ascend", ASCEND_PACKAGE_MANAGER: "brew"
  end

  def caveats
    <<~EOS
      Ascend needs your Straiker key (PAT). The first run asks for it.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ascend --version")
  end
end
