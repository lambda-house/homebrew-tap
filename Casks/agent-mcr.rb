cask "agent-mcr" do
  version "0.2.2"
  sha256 "64aaef66f374103eb0aed79699ce28fe86f104e596028543ada8e549b31742ff"

  url "https://github.com/lambda-house/agent-mcr/releases/download/v#{version}/Agent-MCR_#{version}_aarch64.dmg"
  name "Agent MCR"
  desc "Host Claude Code and Codex sessions that keep running when the window closes"
  homepage "https://github.com/lambda-house/agent-mcr"

  # Previews are GitHub pre-releases, which :github_latest would skip
  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases do |json, regex|
      json.map do |release|
        next if release["draft"]

        match = release["tag_name"]&.match(regex)
        next if match.blank?

        match[1]
      end
    end
  end

  depends_on arch: :arm64
  depends_on macos: :tahoe

  app "Agent MCR.app"

  uninstall quit: "cc.lambdahouse.agent-mcr"

  zap launchctl: [
        "cc.lambdahouse.agent-mcr.harness",
        "cc.lambdahouse.agent-mcr.runner",
      ],
      trash:     [
        "~/Library/Application Support/agent-mcr",
        "~/Library/Caches/agent-mcr",
        "~/Library/Caches/cc.lambdahouse.agent-mcr",
        "~/Library/Preferences/cc.lambdahouse.agent-mcr.plist",
        "~/Library/Saved Application State/cc.lambdahouse.agent-mcr.savedState",
        "~/Library/WebKit/cc.lambdahouse.agent-mcr",
      ]

  caveats <<~EOS
    Agent MCR is a preview. It is not notarized by Apple yet, so macOS
    refuses to open it at first and may refuse again after an upgrade.
    Open it once, then allow it in System Settings > Privacy & Security >
    "Open Anyway" and enter your login password. Or, from a terminal:
      xattr -dr com.apple.quarantine "#{appdir}/Agent MCR.app"

    Agent MCR asks before it starts its background processes. Uninstalling
    leaves them and their sessions running: first end your sessions and
    choose Remove background items in Settings > Harnesses > Background
    processes. To remove the settings and session history as well:
      brew uninstall --zap agent-mcr
  EOS
end
