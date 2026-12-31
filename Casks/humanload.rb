cask "humanload" do
  version "0.11.7"
  sha256 "9842554f5ce6202fced674e1a27c19bbffd3acf76ee8606ba612767f18b1dcd3"

  url "https://downloads.humanload.eu/macos/arm64/#{version}/Humanload.dmg"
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
