class Ascend < Formula
  desc "AI red-team agent that tests AI apps and agents"
  homepage "https://docs.straiker.ai"
  url "https://registry.npmjs.org/@straiker-ai/ascend/-/ascend-0.1.0-beta.65.tgz"
  version "0.1.0-beta.65"
  sha256 "aa6a26ce19624491f821228f72ec67201df96dd7dcd71038aeb77cd18631a30a"
  license :cannot_represent

  depends_on :macos

  on_arm do
    depends_on "node"

    resource "platform" do
      url "https://registry.npmjs.org/@straiker-ai/ascend-darwin-arm64/-/ascend-darwin-arm64-0.1.0-beta.65.tgz"
      sha256 "cc8a91801a450875655874f779fa1266730ead38b928ceb3d73415e27717f23f"
    end
  end

  on_intel do
    # Homebrew has no ready-made node for an Intel Mac and builds it from source for hours, so
    # Node.js's own build is fetched here, at the sha256 nodejs.org publishes for it.
    resource "node" do
      url "https://nodejs.org/dist/v24.23.0/node-v24.23.0-darwin-x64.tar.gz"
      sha256 "fea7684ed898b204119a840a8283e7062eb61c5a185c1965996d2ebfc36ef666"
    end

    resource "platform" do
      url "https://registry.npmjs.org/@straiker-ai/ascend-darwin-x64/-/ascend-darwin-x64-0.1.0-beta.65.tgz"
      sha256 "6baabf5af55cb447d5f1288b1c366c7c5b874399257c62cd5474a38df345ac62"
    end
  end

  def install
    env = { ASCEND_PACKAGE_MANAGER: "brew" }
    if Hardware::CPU.intel?
      # This formula's own Node.js: npm installs the wrapper with it, and the launcher runs on it.
      resource("node").stage { (libexec/"node").install "bin", "lib" }
      ENV.prepend_path "PATH", libexec/"node/bin"
      env[:PATH] = "#{libexec}/node/bin:$PATH"
    end
    # The wrapper finds this Mac's release files in its platform package. Homebrew fetches that
    # package itself, at the sha256 the release recorded, and puts it beside the wrapper: npm skips
    # an optional dependency younger than Homebrew's minimum release age (a day after each release).
    system "npm", "install", *std_npm_args, "--omit=optional"
    platform = Hardware::CPU.arm? ? "darwin-arm64" : "darwin-x64"
    resource("platform").stage do
      (libexec/"lib/node_modules/@straiker-ai/ascend-#{platform}").install Dir["*"]
    end
    (bin/"ascend").write_env_script libexec/"bin/ascend", env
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
