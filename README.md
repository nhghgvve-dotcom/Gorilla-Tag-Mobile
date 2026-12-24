# Gorilla Tag Mobile

An early iOS prototype exploring a mobile take on arm-driven tag gameplay.

## Current prototype

- SwiftUI iOS app shell
- SceneKit forest placeholder scene
- Touchscreen / phone-VR mode selection UI (mode selection is currently a placeholder)
- GitHub Actions workflow that builds an **unsigned** iOS IPA

## Build

Open the repository's **Actions** tab and run **Build Gorilla Tag Mobile IPA**, or push a commit to `main`.

When the workflow succeeds, download the artifact named `Gorilla-Tag-Mobile-unsigned-IPA`.

## Important: signing and installation

The workflow currently creates an **unsigned** IPA. It is useful as a build artifact, but iOS will not install it as-is. Installing on an iPhone requires signing with an appropriate Apple development distribution identity and provisioning profile, then using a compatible installation method.

## Not implemented yet

The current forest is made from simple placeholder geometry. It is not the original Forest map, and this starter does not yet contain Gorilla Tag's arm locomotion, slippery-wall physics, multiplayer networking, or working phone-VR stereoscopic rendering. Those systems need to be implemented and tested next. Only add third-party assets covered by the relevant permission and its conditions.
