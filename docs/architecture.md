# Architecture

Spedition uses Objective-C models, UIKit view controllers, custom views and
layers, and keyed archives for persistence. The original prefix header imports
UIKit and Foundation for Objective-C files, so some model headers depend on
UIKit types without importing UIKit directly.

## Main flow

```mermaid
flowchart TD
    Setup[SPEViewController: players and settings] --> Engine[SPEGameEngine: game state and rules]
    Setup --> Board[SPEBoardViewController: game UI]
    Board <--> Engine
    Engine --> Players[SPEPlayer: cargo, vehicle, money]
    Engine --> Contracts[SPEContract: delivery and reward]
    Engine --> Graph[SPENode: cities, roads, route search]
    Board --> Views[Map, route, contract, player and auction views]
    Engine -. saved through SPETools .-> Saves[GameState archive]
    Setup -. saved through SPETools .-> Settings[GameSettings archive]
```

## Responsibilities

- `SPEViewController` configures players, map selection, auction settings, and
  contract limits. It also loads a saved game and starts the board through a
  storyboard segue.
- `SPEGameEngine` creates map graphs and contracts, tracks turn state, resolves
  movement and deliveries, and evaluates contract combinations for AI players.
  Its header documents the order `rollDice`, `resolveResult`, then `endTurn`.
- `SPENode` represents a city or road point with adjacent nodes. Route search uses
  breadth-first search; road closures remove a node from its neighbors' adjacency
  lists and reopening adds it back. Route results and their reversal matter to
  callers, particularly the multi-stop route methods.
- `SPEPlayer`, `SPEContract` (in `SPEContractCard.*`), and `SPECustomer` hold the
  delivery model. Vehicle capacity and game/UI constants live in `SPEConstants.h`.
- `SPEBoardViewController` coordinates the model with the game board. Custom
  `SPE*View` and layer classes render maps, routes, players, contracts, and auctions.
- `SPETools` saves `GameState`, `GameSettings`, and `BestScore` in the app's
  Documents directory using `NSKeyedArchiver` / `NSKeyedUnarchiver`.

## Restoration constraints

The UI mixes code-created views with storyboard outlets, actions, and segues.
Recreating only an Xcode project will not restore the screens. The localization
macros use named string tables; those tables are missing too.

The saved models use `NSCoding`. Preserve archive keys and class identities when
restoring old saves, or plan and test an explicit format migration. A modern
`NSSecureCoding` conversion requires reviewing the whole saved object graph.

`SPEModel` is an empty class, and `SPETestViewController` / board-design code are
historical development scaffolding. The files alone do not establish which
screens were connected in the missing original project.
