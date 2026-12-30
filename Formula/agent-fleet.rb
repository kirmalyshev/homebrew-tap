# Filled by scripts/homebrew-formula.sh in kirmalyshev/agent-fleet: change the template there,
# not this file.
class AgentFleet < Formula
  # Refuses, before anything is downloaded, a system that no released program runs on.
  class ReleasedPlatform < Requirement
    fatal true

    satisfy(build_env: false) do
      if OS.mac?
        Hardware::CPU.arm?
      else
        Hardware::CPU.intel? && OS::Linux::Glibc.system_version >= "2.39"
      end
    end

    def message
      "agent-fleet has programs for Apple Silicon Macs and for x86_64 Linux with glibc 2.39 or " \
        "newer (Ubuntu 24.04). Elsewhere, build it from source: " \
        "https://github.com/kirmalyshev/agent-fleet/blob/main/docs/START.md"
    end
  end

  desc "Run several AI coding agents at once, on your own machines"
  homepage "https://github.com/kirmalyshev/agent-fleet"
  # The Linux program is the URL of every other system too, for Homebrew wants one to read the
  # formula at all; `ReleasedPlatform` refuses those systems.
  url "https://github.com/kirmalyshev/agent-fleet/releases/download/0.1.12/agent-fleet-x86_64-unknown-linux-gnu"
  sha256 "af7d3183e61538e4151a1003b05ca5e954f22630e405dec10ee8ab373075a3b1"
  license "MIT"

  depends_on "gh"
  depends_on "git"
  depends_on "herdr"
  depends_on ReleasedPlatform

  on_macos do
    on_arm do
      url "https://github.com/kirmalyshev/agent-fleet/releases/download/0.1.12/agent-fleet-aarch64-apple-darwin"
      sha256 "f04410f5f99adcf9c0e63410e252952d3026afa5019b81ac3857c703d58c0524"
    end
  end

  on_linux do
    depends_on "lsof"
  end

  def install
    bin.install Dir["agent-fleet-*"].first => "agent-fleet"
    chmod 0755, bin/"agent-fleet"
  end

  def caveats
    <<~EOS
      Next: run `agent-fleet setup` in your repository's checkout. The start page:
        #{homepage}/blob/main/docs/START.md
      It updates only with `brew upgrade agent-fleet`. Run one release on every machine.
      Before `brew uninstall`, run `agent-fleet setup --remove` or stop the hub, the host and
      their services: they keep running without the program otherwise.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/agent-fleet --version")
    ENV["AGENT_FLEET_HOME"] = ENV["AGENT_FLEET_CONFIG_DIR"] = (testpath/"fleet").to_s
    system bin/"agent-fleet", "init"
    assert_path_exists testpath/"fleet/fleet.toml"
  end
end
