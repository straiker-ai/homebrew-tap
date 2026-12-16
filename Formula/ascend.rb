class Ascend < Formula
  desc "AI red-team agent that tests AI apps and agents"
  homepage "https://docs.straiker.ai"
  url "https://registry.npmjs.org/@straiker-ai/ascend/-/ascend-0.1.0-beta.52.tgz"
  version "0.1.0-beta.52"
  sha256 "8520f66ed8ef07be879e96fac1fce7efb32d8a70a5af86413c8446862301f670"
  license :cannot_represent

  depends_on :macos

  on_arm do
    depends_on "node"

    resource "platform" do
      url "https://registry.npmjs.org/@straiker-ai/ascend-darwin-arm64/-/ascend-darwin-arm64-0.1.0-beta.52.tgz"
      sha256 "fd13f747d425b13bfde1eaab7f6ca2770b7c759c8c27c831a06c0376991b322f"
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
      url "https://registry.npmjs.org/@straiker-ai/ascend-darwin-x64/-/ascend-darwin-x64-0.1.0-beta.52.tgz"
      sha256 "8918e4ebec191a615e46e8c8a3ea5d57ffdd522008e52d486cfb495731c10551"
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
