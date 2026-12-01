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
      url "https://github.com/camunda/d8ctl/releases/download/v0.14.0/d8ctl-darwin-arm64"
      sha256 "383f471d711051a3112139f79e2449c4a615dcd3cd3492295dbc8c9a7009273e"
    end
    on_intel do
      url "https://github.com/camunda/d8ctl/releases/download/v0.14.0/d8ctl-darwin-amd64"
      sha256 "5954275c33d02ebd1a3a1ad86c7b8c84281279a03d82771b7a297c076d028413"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/camunda/d8ctl/releases/download/v0.14.0/d8ctl-linux-arm64"
      sha256 "5d5ce99519660e2551672d3527e969592b98638200b70c527aa9072a4547db91"
    end
    on_intel do
      url "https://github.com/camunda/d8ctl/releases/download/v0.14.0/d8ctl-linux-amd64"
      sha256 "cf16efe70063da139f56fa72511d67ec4b2de37b7087a41b8050efd57d8c9716"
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
