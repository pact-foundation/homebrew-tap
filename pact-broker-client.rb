class PactBrokerClient < Formula
  desc "Client for interacting with Pact Broker"
  homepage "https://github.com/pact-foundation/pact-broker-cli"
  url "https://github.com/pact-foundation/pact-broker-cli.git"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  head do
    url "https://github.com/pact-foundation/pact-broker-cli.git", branch: "main"
    depends_on "rust" => :build
  end

  on_macos do
    on_intel do
      url "https://github.com/pact-foundation/pact-broker-cli/releases/download/v1.0.1/pact-broker-cli-x86_64-apple-darwin.tar.xz"
      sha256 "80881a5776e16c47cf85ff2109be325714998a0adc24857e774e135e327fb24b"
    end

    on_arm do
      url "https://github.com/pact-foundation/pact-broker-cli/releases/download/v1.0.1/pact-broker-cli-aarch64-apple-darwin.tar.xz"
      sha256 "576db5e4bb1487e1dd0b4d8af42d362c9e0966606a1bd7a9fe6cf88f66a59757"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/pact-foundation/pact-broker-cli/releases/download/v1.0.1/pact-broker-cli-x86_64-unknown-linux-musl.tar.xz"
      sha256 "e5113b75e39f64359eb7b8bd1543849bc3324aa396086da703394c260b8debbd"
    end

    on_arm do
      url "https://github.com/pact-foundation/pact-broker-cli/releases/download/v1.0.1/pact-broker-cli-aarch64-unknown-linux-musl.tar.xz"
      sha256 "0b15da3a7c7ce036754617b2c461caf5ba3dff5bbeb37dff9c291e8cb35bfc06"
    end
  end

  def install
    if build.head?
      # Build from source if no precompiled binary is available
      system "cargo", "install", *std_cargo_args
    else
      bin.install "pact-broker-cli" => "pact-broker-client"
    end
  end

  test do
    # Test that the binary is properly linked and executable
    assert_predicate bin/"pact-broker-client", :executable?

    # Test error handling - invalid command should fail gracefully
    shell_output("#{bin}/pact-broker-client invalid-command", 2)

    # Test the pact-broker-client command with an inaccessible broker
    args = [
      "list-latest-pact-versions",
      "--broker-base-url",
      "http://localhost:9292",
    ]
    output = shell_output("#{bin}/pact-broker-client #{args.join(" ")} 2>&1", 1)

    # Should fail gracefully when broker is not accessible
    assert_match(/Failed to access pact broker/, output)
  end
end
