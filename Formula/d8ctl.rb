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
      url "https://github.com/camunda/d8ctl/releases/download/v0.16.1/d8ctl-darwin-arm64"
      sha256 "37bd440031462df0944e91ebf8bf4df204df01c203785c74f43ee46a4cec32c3"
    end
    on_intel do
      url "https://github.com/camunda/d8ctl/releases/download/v0.16.1/d8ctl-darwin-amd64"
      sha256 "283fd875cb319f26aa2f2918d5694e635f7dbc5f9dc924d1fc8d0150295cd313"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/camunda/d8ctl/releases/download/v0.16.1/d8ctl-linux-arm64"
      sha256 "5081afff4656548cb81de8e3d6d2296e1e3e511d6f6619357ba185c364497a7e"
    end
    on_intel do
      url "https://github.com/camunda/d8ctl/releases/download/v0.16.1/d8ctl-linux-amd64"
      sha256 "95c52eb4b9b8b8f58f925eb67605455d8c0761f78708de134f9226a1731af2e6"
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
