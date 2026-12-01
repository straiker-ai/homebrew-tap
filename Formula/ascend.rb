class Ascend < Formula
  desc "AI red-team agent that tests AI apps and agents"
  homepage "https://docs.straiker.ai"
  url "https://registry.npmjs.org/@straiker-ai/ascend/-/ascend-0.1.0-beta.36.tgz"
  version "0.1.0-beta.36"
  sha256 "b4a3b7e11396bdd2a46980e8e63ff8513f21eac29cb0f44418fafc4b3422f5f0"
  license :cannot_represent

  depends_on :macos
  depends_on "node"

  on_arm do
    resource "platform" do
      url "https://registry.npmjs.org/@straiker-ai/ascend-darwin-arm64/-/ascend-darwin-arm64-0.1.0-beta.36.tgz"
      sha256 "087a19e8afe8dd67a8619687a168eb9fe4669b3a030035dc0cc85bdf1a73264e"
    end
  end

  on_intel do
    resource "platform" do
      url "https://registry.npmjs.org/@straiker-ai/ascend-darwin-x64/-/ascend-darwin-x64-0.1.0-beta.36.tgz"
      sha256 "639e3bec6fa9c677ad3ac913bf0fb9f48b965b2c74ab602fcf21aa24fb534832"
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
