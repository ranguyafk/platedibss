# PlateDibs
Build on a Mac: `brew install xcodegen`, then `xcodegen` in this folder and open PlateDibs.xcodeproj.
(Or make a new SwiftUI app in Xcode, delete its starter files and drag in Sources.)

Before release:
- Compile and test; this has not been built.
- Verify Illinois plate types and rules on ilsos.gov. Motorcycle limits are not separately modeled.
- Add plate types, rules and direct plate-check links for the other 49 states, and test every link.
- Add an app icon, host the privacy policy at a public URL, have the legal text reviewed.
- Before adding AdMob: update the privacy policy, App Privacy answers and tracking consent.

Plate images and names: github.com/jonkeegan/us-license-plates (June/July 2023 snapshot; no license file). Get permission before release. Add the Plates folder as a folder reference if not using XcodeGen.
