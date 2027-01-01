cask "linkgate" do
  version "0.4.17"
  sha256 "16473a78af46f409ab0258b5d86e660c609cf64fc6ab4595f7264e90f33b1bba"

  url "https://github.com/jasonwentf/linkgate/releases/download/v#{version}/Linkgate-#{version}.dmg"
  name "Linkgate"
  desc "Transparent local HTTP reverse proxy with route failover"
  homepage "https://github.com/jasonwentf/linkgate"

  livecheck do
    url :url
    strategy :github_releases
  end

  # This released DMG predates guarded package removal. The first update PR
  # changes only version and sha256 and enables the first supported build.
  disable! date: "2026-12-04", because: "this build predates safe cask upgrades" if version.to_s == "0.4.2"

  depends_on macos: :ventura

  app "Linkgate.app"

  # Do not use `uninstall launchctl:` here: the service label is shared with
  # the legacy install script. The bundled kernel verifies its binary and
  # config ownership before changing or stopping the LaunchAgent.
  uninstall quit:   "dev.linkgate.app",
            script: {
              executable:   "#{appdir}/Linkgate.app/Contents/MacOS/linkgate",
              args:         ["-uninstall", "-package-detach"],
              sudo:         false,
              sudo_as_root: false,
            }

  caveats <<~EOS
    Linkgate is ad-hoc signed and not notarized. If macOS blocks the first launch,
    open System Settings → Privacy & Security and choose Open Anyway. macOS
    may ask you to approve it again after a future upgrade.

    Launch Linkgate.app from Applications, not from the mounted DMG. The tray
    registers the kernel as a per-user LaunchAgent on first launch.

    Homebrew upgrades can remove that LaunchAgent registration while preserving
    your configuration. After an upgrade, open Linkgate from Applications and
    choose “恢复后台服务” in the tray menu when the kernel is not connected.
    This is a deliberate manual recovery action; an explicit uninstall is never
    reversed automatically.

    Uninstalling the cask preserves all files under ~/.linkgate, including your
    configuration, token, logs, and install-state marker.
  EOS
end
