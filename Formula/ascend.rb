class Ascend < Formula
  desc "AI red-team agent that tests AI apps and agents"
  homepage "https://docs.straiker.ai"
  url "https://registry.npmjs.org/@straiker-ai/ascend/-/ascend-0.1.0-beta.40.tgz"
  version "0.1.0-beta.40"
  sha256 "794dfd4c9e1c79eb177fcb796d137b0e4bb1403f2eb9d340eccbe703f54b4c94"
  license :cannot_represent

  depends_on :macos
  depends_on "node"

  on_arm do
    resource "platform" do
      url "https://registry.npmjs.org/@straiker-ai/ascend-darwin-arm64/-/ascend-darwin-arm64-0.1.0-beta.40.tgz"
      sha256 "6b843a3ed0198aedb0ff410e6a726e0cc9ab690dcaf63dc829384b07fb5e1ef1"
    end
  end

  on_intel do
    resource "platform" do
      url "https://registry.npmjs.org/@straiker-ai/ascend-darwin-x64/-/ascend-darwin-x64-0.1.0-beta.40.tgz"
      sha256 "888edcb27213138c2766c98957e2412c7cd2c9ea0f6ae703ca89849c4e013434"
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
