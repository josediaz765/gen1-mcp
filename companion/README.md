# Companion moves

![The gun, the sword and a few moves](preview.jpg)

71 emotes, 19 sword moves and 12 gun moves for Roblox characters, R6 and R15. The Gen1 hub uses this module for its companion, and it works in any script of yours.

```lua
local Moves = loadstring(game:HttpGet("https://raw.githubusercontent.com/josediaz765/gen1-mcp/main/companion/CompanionMoves.luau"))()
local actor = Moves.new(game.Players.LocalPlayer.Character)

actor:Play("backflip")
actor:Play("super combo")
actor:Play("full auto")
actor:Play("burst", {At = workspace.Target})   -- a part, a model or a Vector3
actor:Play("dance", {Seconds = 10})
actor:Play("bow", {After = true})              -- when the current one is over
actor:Stop()
actor:Destroy()                                -- takes the weapons away and gives the character back
```

Only you see what it moves. It does no damage and sends nothing to the game.

## Moves

**Emotes:** wave, dance, dance 2, dance 3, griddy, floss, take the l, moonwalk, robot, breakdance, running man, disco, twist, chicken dance, sprinkler, worm, hype, macarena, gangnam, air guitar, headbang, dab, backflip, frontflip, double backflip, side flip, cartwheel, handstand, spin, tornado kick, superhero landing, aura, cheer, laugh, clap, victory, flex, bow, kneel, salute, point, come here, heart, blow kiss, kick, punch, fight combo, pushups, jumping jacks, zombie, sneak, facepalm, shrug, think, confused, nod, no, cross arms, hands on hips, phone, cry, scared, angry, dizzy, faint, stretch, look around, sit, sleep, meditate, t-pose

**Sword:** combo, super combo, ultra combo, slash, backslash, cross slash, heavy slash, overhead, uppercut, thrust, triple thrust, spin slash, whirlwind, dash, iaido, slam, sword wave, block, flourish, and draw and sheathe

**Gun:** shoot, double tap, burst, full auto, hip fire, crouch shot, jump shot, roll shot, gun combo, aim, reload, inspect, and draw gun and holster

The number of a Roblox animation works too: `actor:Play("507771019")`. Wave, dance, cheer, laugh and point are Roblox's own animations.

## The gun

It holds 30 rounds and reloads by itself when it is empty. Each shot has a flash, a casing that falls, a tracer and a hit: sparks, dust and a bullet hole that fades. What a bullet met is told to you, so a game of your own can use it:

```lua
local actor = Moves.new(character, {Hit = function(hit) print(hit.Instance, hit.Position, hit.Model) end})
```

`hit.Model` is the character that was hit, or nil. `actor:Ammo()` gives the rounds that are left.

## Options

`Moves.new(character, options)`. All are optional, and each except `Hit` may be a function that gives the value.

| Option | What it does |
|---|---|
| `Aim` | What the gun points at: a part, a model or a `Vector3`. Without it, straight ahead |
| `Hit` | Called with what each bullet met |
| `Color` | Glow of the sword: blue, red, green, purple, pink, gold, yellow, white, orange, cyan, black, or a `Color3` |
| `Volume` | 0 to 1, for all sounds |
| `Look` | A part the head turns to |
| `Idle` | `true` for small moves while it stands around |
| `Ignore` | A list of things bullets and the wall and floor checks skip |
| `Manual` | `true` when you call `actor:Step(dt)` yourself, in `RunService.Stepped` |

`Play` gives back the steps it will do, or `nil` and what was wrong. `Moves.Find("back flips")` turns what somebody typed into the name of a move. `actor:Paint("red")` recolors the sword.

## Good to know

- The models, textures, sounds and pictures are in `arms-2`, about 3 MB. They are downloaded once into `XLQPGen1Modules` in your executor's workspace. Until they are there, and where meshes are not possible, simple weapons take their place.
- The hub keeps the module and looks for a newer `version.json` when it starts. A new version is used from the next start on. To publish a change, raise `Version` in `CompanionMoves.luau` and `version.json` together. Changed files get a new folder.
- `sword-1` belongs to version 1.0.0 and stays for hubs that still use it.
