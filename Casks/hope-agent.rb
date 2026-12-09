cask "hope-agent" do
  arch arm: "aarch64", intel: "x64"

  version "0.79.0"
  sha256 arm:   "fadc61e913e3f8c2a0d07fe8cebd4caa31f90f2a9fa4ac3252c62b36f8800535",
         intel: "a5520b04a1835f3ad18e56fb09d397c0f337109ae8fcec16b2369a5417392bc0"

  url "https://github.com/shiwenwen/hope-agent/releases/download/v#{version}/Hope.Agent_#{version}_#{arch}.dmg"
  name "Hope Agent"
  desc "Local-first AI assistant with cross-device sessions and IM channel routing"
  homepage "https://github.com/shiwenwen/hope-agent"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: ">= :big_sur"

  app "Hope Agent.app"

  binary "#{appdir}/Hope Agent.app/Contents/MacOS/hope-agent"

  caveats <<~EOS
    The bundle is not yet code-signed or notarized. The installer clears
    the macOS quarantine attribute so first launch should work without
    extra steps, but you may still see a Gatekeeper warning. If macOS
    refuses to open the app, run:

      sudo xattr -cr "/Applications/Hope Agent.app"

    Launch the desktop app from Launchpad/Spotlight, or `open -a "Hope Agent"`.

    The `hope-agent` shell command is also installed for the headless modes:
      hope-agent server start   # HTTP/WS daemon (no GUI)
      hope-agent acp            # ACP stdio for IDE integrations

    Updates are delivered by the app's built-in updater, not by Homebrew.
    After install, `brew upgrade` will not touch this cask — the desktop
    app prompts you when a new release is published, and the `hope-agent`
    CLI shares the same binary so it stays in sync automatically. To force
    a reinstall from this tap (for example to recover from a broken
    install), run:

      brew reinstall --cask hope-agent
  EOS

  postflight do
    # Strip the quarantine xattr so first launch does not trip Gatekeeper
    # for unsigned/un-notarized builds. Safe to ignore failures — if the
    # xattr is already absent xattr returns non-zero.
    system_command "/usr/bin/xattr",
                   args: ["-rd", "com.apple.quarantine", "#{appdir}/Hope Agent.app"],
                   sudo: false,
                   must_succeed: false
  end

  zap trash: [
    "~/Library/Application Support/ai.hopeagent.desktop",
    "~/Library/Caches/ai.hopeagent.desktop",
    "~/Library/Preferences/ai.hopeagent.desktop.plist",
    "~/Library/Saved Application State/ai.hopeagent.desktop.savedState",
    "~/Library/WebKit/ai.hopeagent.desktop",
    "~/.hope-agent",
  ]
end
