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
      url "https://github.com/camunda/d8ctl/releases/download/v0.18.1/d8ctl-darwin-arm64"
      sha256 "f98257bb9190cd356a85de15609d32b386856fde442edd4ff6d03e79b9861e36"
    end
    on_intel do
      url "https://github.com/camunda/d8ctl/releases/download/v0.18.1/d8ctl-darwin-amd64"
      sha256 "c8c2ea2833f2c27b4072dfa3261fac7e437428b060c420ba948f89c024e669f6"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/camunda/d8ctl/releases/download/v0.18.1/d8ctl-linux-arm64"
      sha256 "f90730cd3f75bc8cfbc9d55c3027a36eeea948df69f88f4743a725d7676840cd"
    end
    on_intel do
      url "https://github.com/camunda/d8ctl/releases/download/v0.18.1/d8ctl-linux-amd64"
      sha256 "fdb7b0d83f2be0c94d7d028e8eb8b524e219edec0996b2cd3126494e9229f101"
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
