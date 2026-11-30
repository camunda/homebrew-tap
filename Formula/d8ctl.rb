class D8ctl < Formula
  desc "One CLI for every Camunda API, built for agents"
  homepage "https://camunda.github.io/d8ctl/"
  license "Apache-2.0"

  # Prebuilt release binaries; `.github/workflows/update.yml` bumps the version
  # and checksums (from each asset's .sha256 sidecar) when camunda/d8ctl releases.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  on_macos do
    on_arm do
      url "https://github.com/camunda/d8ctl/releases/download/v0.13.1/d8ctl-darwin-arm64"
      sha256 "84b74852fbce0fabc469d3dd927cd22f83f0739c2725a73628394f5a5cf209df"
    end
    on_intel do
      url "https://github.com/camunda/d8ctl/releases/download/v0.13.1/d8ctl-darwin-amd64"
      sha256 "7e30c3d96f7b32d50b1ae273de3b4abdb8435ec2e0567b824e5872a30dac4976"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/camunda/d8ctl/releases/download/v0.13.1/d8ctl-linux-arm64"
      sha256 "c0f8489516ab461f5a15e0dca5dab12564deaaf9d8d99fd1c5d93d6036108899"
    end
    on_intel do
      url "https://github.com/camunda/d8ctl/releases/download/v0.13.1/d8ctl-linux-amd64"
      sha256 "64e647128b39462268f3a0d0193823ccdb4af233bd68d4f98c9f029457f83f1d"
    end
  end

  # Releases are flagged pre-release while d8ctl is 0.x, which the
  # :github_releases strategy skips, so check tags.

  def install
    bin.install Dir["d8ctl-*"].first => "d8ctl"
    # Release assets are bare binaries; the download doesn't keep the exec bit.
    chmod 0755, bin/"d8ctl"
    generate_completions_from_executable(bin/"d8ctl", "completion")
  end

  test do
    assert_match "d8ctl #{version} ", shell_output("#{bin}/d8ctl --version")
    assert_match "topology", shell_output("#{bin}/d8ctl __complete cluster topo")
    # No server needed: a refused connection is a structured network error (exit 7).
    output = shell_output("#{bin}/d8ctl cluster topology get --camunda-rest-address=http://127.0.0.1:9 2>&1", 7)
    assert_match "\"kind\":\"network\"", output
  end
end
