class Ascend < Formula
  desc "AI red-team agent that tests AI apps and agents"
  homepage "https://docs.straiker.ai"
  url "https://registry.npmjs.org/@straiker-ai/ascend/-/ascend-0.1.0-beta.37.tgz"
  version "0.1.0-beta.37"
  sha256 "a9fc26015a4376cf0f95d41fe0212bcc8253dea5b924c12ab8dff8362f60c16d"
  license :cannot_represent

  depends_on :macos
  depends_on "node"

  on_arm do
    resource "platform" do
      url "https://registry.npmjs.org/@straiker-ai/ascend-darwin-arm64/-/ascend-darwin-arm64-0.1.0-beta.37.tgz"
      sha256 "7dd81fff97beaf890d914b4efdfca797045e6a82cb822352f588613688de4401"
    end
  end

  on_intel do
    resource "platform" do
      url "https://registry.npmjs.org/@straiker-ai/ascend-darwin-x64/-/ascend-darwin-x64-0.1.0-beta.37.tgz"
      sha256 "a0d5cac2278ce6e433ff336a896ab3e6c687e29c8697114cc66e0abcc6f97715"
    end
  end

  def install
    # The wrapper finds this Mac's release files in its platform package. Homebrew fetches that
    # package itself, at the sha256 the release recorded, and puts it beside the wrapper: npm skips
    # an optional dependency younger than Homebrew's minimum release age (a day after each release).
    system "npm", "install", *std_npm_args, "--omit=optional"
    platform = Hardware::CPU.arm? ? "darwin-arm64" : "darwin-x64"
    resource("platform").stage do
      (libexec/"lib/node_modules/@straiker-ai/ascend-#{platform}").install Dir["*"]
    end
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
