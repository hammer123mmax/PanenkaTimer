# Panenka Timer

A small SwiftUI iOS app for timing the steps when cooking pork tenderloin. Adjust the meat's weight, start the timer, and receive notifications for each step.

## Build

Generate the Xcode project with XcodeGen, then build `PanenkaTimer` in Xcode. The GitHub Actions workflow builds an unsigned IPA on pushes and can also be started manually; it publishes the IPA as an artifact and a GitHub release.

The app targets iOS 16 and later. The IPA is unsigned and must be signed before installation on a device.
