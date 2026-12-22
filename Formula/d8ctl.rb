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
      url "https://github.com/camunda/d8ctl/releases/download/v0.16.0/d8ctl-darwin-arm64"
      sha256 "1dc337cdc437e366b5b900eca7d1b0707cb97a6d1c2f8eec5a527669febf123c"
    end
    on_intel do
      url "https://github.com/camunda/d8ctl/releases/download/v0.16.0/d8ctl-darwin-amd64"
      sha256 "3f1446bd2d88f6c4bcfc83d08ec8917719d8da8452791949230841f29004d6fc"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/camunda/d8ctl/releases/download/v0.16.0/d8ctl-linux-arm64"
      sha256 "4b1f9a909839e3e0eedaadc183c2bb2dccc0b4edce07a908d3eda93dceb463fb"
    end
    on_intel do
      url "https://github.com/camunda/d8ctl/releases/download/v0.16.0/d8ctl-linux-amd64"
      sha256 "8dd8529837815d2159a728409197be0837a9090fc39194fe894c23344b886082"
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
