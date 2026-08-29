# Aether

A color-matching arcade game for iOS. Guide a spirit that shifts between colors and catch the falling shards that match your current color — gold shards act as wildcards. Chain catches to build combos with score multipliers up to 5x.

## Features

- Color-matching core loop with wildcard gold shards
- Combo tiers with escalating score multipliers (1.0x – 5.0x)
- Difficulty progression system
- Game over screen with score summary
- Audio and haptic feedback
- Persistent game data store

## Tech Stack

SwiftUI · Swift 6 · iOS 17+ · XcodeGen

## Getting Started

```bash
xcodegen generate
xcodebuild -project Aether.xcodeproj -scheme Aether \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build
```

Unit tests:

```bash
xcodebuild -project Aether.xcodeproj -scheme Aether \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test
```
