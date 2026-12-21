# Restoring a runnable app

This checkout is an incomplete source archive. There is no supported Xcode build
command, simulator run, or playable release yet. The checklist below separates
recovering original files from modernizing the application.

## Missing from this snapshot

| Component | Evidence / impact |
| --- | --- |
| `Spedition.xcodeproj` | No project, target settings, resource membership, or shared schemes |
| iPhone and iPad storyboards | Controllers reference outlets, actions, and segues; original filenames were `Main_iPhone.storyboard` and `Main_iPad.storyboard` |
| App and test `Info.plist` | Original bundle configuration is absent |
| Localization files | Named `NSLocalizedStringFromTable` lookups survive, but `.strings` files do not |
| Europe map | Catalog references `Maps/EUR_BIG_D3.imageset/EUR_BIG_D3.png`, which is absent |
| Japan map | Catalog references `Maps/japan_3.imageset/japan_3.png`, which is absent |
| Audio and background video | Controllers request WAV sounds and `truck_bg2.mp4`; these media are absent |
| In-app help | `SPEHelpViewController` loads `SpeditionHelp.htm` or `SpeditionHelp_iPhone.htm`; neither is present |

The eastern US map and the remaining referenced catalog images are present.
The source dates from 2014; the archive import was committed in December 2026.

## 1. Recover the original resources

Prefer original backups or fully downloaded iCloud files. An `.icloud` placeholder
is not the resource itself. Recover the project, storyboards, property lists,
translations, maps, help, and media into a separate working copy, then compare
against this archive before committing.

Keep signing certificates, provisioning profiles, device identifiers, personal
Xcode state, and generated build output out of Git. Preserve copyright notices.
Verify code and artwork rights before adding a license or recovered assets.

## 2. Reconstruct the build if recovery is incomplete

Use a current Xcode installation on macOS with an iOS simulator. Create application
and XCTest targets, add the relevant Objective-C files and asset catalog, and
inspect imports to configure UIKit, Foundation, QuartzCore, AVFoundation, and
AudioToolbox. Account for the original `Spedition-Prefix.pch` dependency.

Recreate the app's entry point, property list, controller hierarchy, storyboard
outlets/actions, segue identifiers, and bundle resources. Choose and document a
supported deployment target; the old prefix-header SDK check does not establish
compatibility with modern iOS.

Do not assume every historical debug/design controller belongs in the app target.
Use a simulator first so restoring the build does not require signing credentials.

## 3. Modernize against a running baseline

- Replace `UIWebView` in the help screen with `WKWebView` and restore the help content.
- Review legacy keyed archiving and add secure decoding with save compatibility checks.
- Handle missing media paths and failed save/load operations without crashing or
  losing a valid saved game.
- Review fixed frame sizes, orientation, safe areas, and accessibility on current
  iPhone and iPad simulators.
- Replace the unconditional `XCTFail` template with meaningful tests for routing,
  closed roads, cargo limits, turn resolution, and save round trips.

## 4. Verify and document the result

Run `python3 scripts/check_archive.py` after resource recovery. Remove a map from
`KNOWN_MISSING_ASSETS` once its original image has been restored; a stale exception
is reported by the checker.

Only add iOS build/test CI once a shared scheme and a reproducible simulator build
exist. Verify human and AI turns, auctions on/off, each map, vehicle upgrades,
contract expiration, game completion, and save/resume. Capture real simulator
screenshots, document exact build/run commands, and update the README status after
those checks pass.
