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
      url "https://github.com/camunda/d8ctl/releases/download/v0.15.0/d8ctl-darwin-arm64"
      sha256 "cfee43f97dd0bfe33a0859114c1762fd157ff5aa1e6aeb985dacac4e0eb2c5cb"
    end
    on_intel do
      url "https://github.com/camunda/d8ctl/releases/download/v0.15.0/d8ctl-darwin-amd64"
      sha256 "0b2b81149284b23f24e019204f56500b1bb2c9b4541e22cf2260b8c66bb3ddd4"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/camunda/d8ctl/releases/download/v0.15.0/d8ctl-linux-arm64"
      sha256 "6aa9ab9cafb1f5be6a4d30524d302585cdbf53b52738630052a089c074544aa3"
    end
    on_intel do
      url "https://github.com/camunda/d8ctl/releases/download/v0.15.0/d8ctl-linux-amd64"
      sha256 "d3e5df9003fe619948dcaba71908c4837d7ca8b9c8bbef9b08f9c9a2cf14da0f"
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
