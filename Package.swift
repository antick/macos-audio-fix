// swift-tools-version:5.9
import PackageDescription

let package = Package(
  name: "fixaudio",
  platforms: [.macOS(.v12)],
  targets: [
    .executableTarget(name: "fixaudio", path: "Sources/fixaudio")
  ]
)
