# Spedition

![Spedition — a transport strategy game for iOS, with original yellow truck artwork](docs/images/spedition.png)

[![Archive checks](https://github.com/hanzzo/spedition/actions/workflows/archive.yml/badge.svg)](https://github.com/hanzzo/spedition/actions/workflows/archive.yml)

**Take contracts. Plan routes. Deliver cargo.**

Spedition is an original Objective-C / UIKit transport strategy game for iPhone
and iPad, created in 2014. Players run deliveries between cities, compete for
contracts, and upgrade their vehicles. This repository preserves the surviving
source and artwork.

> **Source archive:** the original Xcode project and several required resources
> are missing. The app cannot currently be built or played from this checkout.
> The automated checks validate the archive, not an iOS build.

## The game

The surviving implementation includes:

- Human and AI players, with a turn-based game loop and dice-based movement.
- Delivery contracts with cargo capacity, rewards, and configurable expiration.
- Optional auctions and vehicle upgrades from vans to trucks and trailers.
- City and road networks for Europe, the eastern United States, and Japan.
- Route planning, temporary road closures, and AI evaluation of contract combinations.
- Saved games, game settings, and a best-score table.

The eastern US map is preserved below. Europe and Japan have game logic and asset
catalog entries, but their map images are missing.

<details>
<summary>View original eastern US map artwork</summary>

![Original eastern United States map artwork; not a gameplay screenshot](docs/images/east-us-map.png)

*Original map asset, reduced for this page. This is artwork, not a gameplay screenshot.*

</details>

## Explore the source

| Start here | What it contains |
| --- | --- |
| [SPEGameEngine.m](Spedition/SPEGameEngine.m) | Turns, contracts, map setup, and AI decisions |
| [SPENode.m](Spedition/SPENode.m) | City/road graph and breadth-first route search |
| [SPEBoardViewController.m](Spedition/SPEBoardViewController.m) | Game board, player actions, auctions, and animations |
| [SPEPlayer.m](Spedition/SPEPlayer.m) | Player state, vehicles, and cargo capacity |
| [SPETools.m](Spedition/SPETools.m) | Persistence, currency formatting, and drawing helpers |
| [Images.xcassets](Spedition/Images.xcassets) | Original vehicles, cargo, dice, icons, and map artwork |

Read the [architecture guide](docs/architecture.md) for the main relationships,
and the [restoration guide](docs/restoration.md) for missing files and the path
back to a runnable app.

## Check the archive

Python 3.10 or newer is sufficient; no third-party packages or Xcode are needed:

```sh
git clone https://github.com/hanzzo/spedition.git
cd spedition
python3 scripts/check_archive.py
```

The checker validates asset catalog JSON, referenced image files, local source
imports, documentation links, and repository hygiene. It reports the two known
missing maps explicitly and fails on additional missing assets. GitHub Actions
runs the same checks on pushes and pull requests.

The original XCTest file is a template containing an unconditional failure;
it is preserved as historical source and is not a working test suite.

## Contributing and rights

See [CONTRIBUTING.md](CONTRIBUTING.md) before submitting a restoration or cleanup.
Build output, iCloud placeholders, signing credentials, and personal Xcode state
are excluded from the repository.

Original copyright notices are retained. No open-source license has been granted
in this repository; public availability does not grant permission to reuse or
redistribute the code or artwork.
