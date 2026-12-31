cask "humanload" do
  version "0.11.6"
  sha256 "d06cf213adbaca396111b8682a881f216842cf5b43d74330f1240b950c783a07"

  url "https://downloads.humanload.eu/macos/arm64/#{version}/Humanload.dmg",
      verified: "downloads.humanload.eu/"
  name "Humanload"
  desc "Menu bar app for measuring the work of supervising coding agents"
  homepage "https://humanload.dev/"

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: ">= :tahoe"

  app "Humanload.app"

  caveats <<~EOS
    Open Humanload from /Applications to set up or transfer your Collector.
    Before uninstalling this cask, choose Remove Humanload in the app and
    finish removal while online.
  EOS
end
