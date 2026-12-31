cask "humanload" do
  version "0.11.10"
  sha256 "c90b01ca54ee0ab6ef0ff5724fa2d97d58b844f965aeb181da6f246bec0525c7"

  url "https://downloads.humanload.eu/macos/arm64/#{version}/Humanload-#{version}-arm64.dmg"
  name "Humanload"
  desc "Menu bar app for measuring the work of supervising coding agents"
  homepage "https://humanload.dev/"

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :tahoe

  app "Humanload.app"

  uninstall quit: "eu.humanload.app"

  caveats <<~EOS
    If you used the old formula, follow the migration steps in the tap README
    before opening Humanload. Once the app works, remove the old binary with
      brew uninstall --formula humanload

    Open Humanload from /Applications to finish setup.
    Before uninstalling this cask, choose Remove Humanload in the app and
    finish removal while online. Then quit the app.
  EOS
end
