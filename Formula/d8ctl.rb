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
      url "https://github.com/camunda/d8ctl/releases/download/v0.17.1/d8ctl-darwin-arm64"
      sha256 "7eb83e18d654a679f873c76b6be7edafe255b6c6f07bbfeacbb931e556792ed7"
    end
    on_intel do
      url "https://github.com/camunda/d8ctl/releases/download/v0.17.1/d8ctl-darwin-amd64"
      sha256 "1b98aed080e28b5295e145bdab1a8a45d88167aca0a61ff881e4ec7d2716bb4b"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/camunda/d8ctl/releases/download/v0.17.1/d8ctl-linux-arm64"
      sha256 "ece73e4ba64dbee853d0ae0cd6db8f12f99df45a1917ff3c25beb08e64cd7fcd"
    end
    on_intel do
      url "https://github.com/camunda/d8ctl/releases/download/v0.17.1/d8ctl-linux-amd64"
      sha256 "d09d13ee0261a2a7ca1b6fb91385cb6744ef9c078d2c2475d3b44a45e5bd5d4b"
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
