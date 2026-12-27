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
      url "https://github.com/camunda/d8ctl/releases/download/v0.20.0/d8ctl-darwin-arm64"
      sha256 "f3e712afc8651fbeccf845903d09728aad60504468d794a0aeb45ca1565c5613"
    end
    on_intel do
      url "https://github.com/camunda/d8ctl/releases/download/v0.20.0/d8ctl-darwin-amd64"
      sha256 "91c77e0fb4fb52d59fd6148e55e5b7467448ca3c42d5dcfe6d1422652a57cae8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/camunda/d8ctl/releases/download/v0.20.0/d8ctl-linux-arm64"
      sha256 "879d5c9cb5f515e7f5e269d5553267dbd214de3cae4011e305eb5c6a76ecd16d"
    end
    on_intel do
      url "https://github.com/camunda/d8ctl/releases/download/v0.20.0/d8ctl-linux-amd64"
      sha256 "140bf1264f218cdf355a8d7f99a746278ea8fc28ea7e35adf130c61aed2114ff"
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
