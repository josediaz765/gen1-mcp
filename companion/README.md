# Companion moves

![The sword in four moves](preview.png)

42 emotes and 12 sword moves for Roblox characters, R6 and R15. The Gen1 hub uses this module for its companion, and it works in any script of yours.

```lua
local Moves = loadstring(game:HttpGet("https://raw.githubusercontent.com/josediaz765/gen1-mcp/main/companion/CompanionMoves.luau"))()
local actor = Moves.new(game.Players.LocalPlayer.Character)

actor:Play("backflip")
actor:Play("super combo")
actor:Play("dance", {Seconds = 10})
actor:Play("bow", {After = true})   -- when the current one is over
actor:Stop()
actor:Destroy()                     -- takes the sword away and gives the character back
```

Only you see what it moves. It does no damage and sends nothing to the game.

## Moves

**Emotes:** wave, dance, dance 2, dance 3, griddy, floss, take the l, moonwalk, robot, breakdance, air guitar, headbang, dab, backflip, frontflip, cartwheel, handstand, spin, cheer, laugh, clap, victory, flex, bow, salute, point, kick, punch, pushups, jumping jacks, zombie, facepalm, shrug, think, nod, no, stretch, look around, sit, sleep, meditate, t-pose

**Sword:** combo, super combo, slash, backslash, overhead, uppercut, thrust, spin slash, dash, slam, block, flourish, and draw and sheathe

The number of a Roblox animation works too: `actor:Play("507771019")`. Wave, dance, cheer, laugh and point are Roblox's own animations.

## Options

`Moves.new(character, options)`. All are optional, and each may be a function that gives the value.

| Option | What it does |
|---|---|
| `Color` | Glow of the sword: blue, red, green, purple, pink, gold, yellow, white, orange, cyan, black, or a `Color3` |
| `Volume` | 0 to 1, for the sword and jump sounds |
| `Look` | A part the head turns to |
| `Idle` | `true` for small moves while it stands around |
| `Ignore` | A list of things the wall and floor checks skip |
| `Manual` | `true` when you call `actor:Step(dt)` yourself, in `RunService.Stepped` |

`Play` gives back the steps it will do, or `nil` and what was wrong. `Moves.Find("back flips")` turns what somebody typed into the name of a move. `actor:Paint("red")` recolors the sword.

## Good to know

- The sword is four meshes in `sword-1`, one for each material. They are downloaded once into `XLQPGen1Modules` in your executor's workspace. Until they are there, and where meshes are not possible, a simple sword takes their place.
- The hub keeps the module and looks for a newer `version.json` when it starts. A new version is used from the next start on. To publish a change, raise `Version` in `CompanionMoves.luau` and `version.json` together. A changed sword gets a new folder.
