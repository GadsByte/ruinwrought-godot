# Ruinwrought | Godot skirmish alpha

Open project.godot with standard Godot 4.8 and press F5. No add-ons.
For a Windows executable install matching Godot export templates, create builds/
and use Project > Export > Windows Desktop. Or run the Godot executable with
`--headless --export-release "Windows Desktop" builds/Ruinwrought.exe`.

## First duel
Choose 2 players and Local hotseat. P1 starts. Pick any bright friendly piece.
Selection commits the activation. Click adjacent green hexes to walk one step
at a time. Choose Attack, Heal or Skill then click a highlighted target.
After an action the cursor returns to Move. Click your own captain to cast
an area command. End activation passes immediately. When no ordinary actions
remain the game advances automatically. Dim pieces have acted. Wheel zoom,
right drag pan. Centre restores the default view. Leave returns to setup.

## Friends online
Host sets everyone's factions and options. Guests enter the host's reachable
IP and select Join by IP. Connection order assigns seats. Starts automatically
when full. Use a trusted LAN or private overlay network, or arrange inbound
UDP 24568 to the host for internet play. No relay, directory, encryption,
authentication, account, reconnect or persistence. A disconnect ends the room.
Host runs rules and broadcasts full snapshots. Use trusted playtesters only.

## Experimental rules
Six units = three infantry, heavy, captain and medic. Expanded adds ranger
and specialist. Gallows infantry use crossbows. Each role has a hover hint.
Fixed damage G3 R2 M2 H5 C5 S2. Bounded rolls uniformly within one of base.
Dice uses d4, d6 or 2d6 by power. Projector replaces its attack with a
three-hex fan centred on a target, 4 primary and 2 sides before variation.
Breaker gains one after walking two steps. Range is one except Rangers (up
to three, blocked by living units on any shortest route). Shooting stops movement.
Heal restores three. Medic specials replace Heal. Captain and medic specials
unlock round two and work once. Captain commands affect other own units
within two until round end. Specialist actions refresh each round.
Brace spends the attack to subtract one from the next hit before next activation.
Delay before selection once per round if behind on ready units.

Objective near you belongs to your opponent. Either side pays two to enter
and halves damage rounded up. Start there and Claim your own once for +3 HP
and +2 next attack. ! deals hazard damage on entry. Mire costs two.
Automatic reactions include Legionary retreat and Alchemist rescue.
Blocked Behemoth pushes pin for one activation. Select pinned units to skip.
Corpses block until round end. Warder kills prevent revival. Rotate initiative.
Last survivor wins, otherwise highest proportion of HP after eight rounds.
Equal scores draw.

## Battlefields
The original 9 by 8 duel map is unchanged. Larger maps grow in both
dimensions and deploy every unit on one of the outer two tile layers, with
open space between the starting armies and one centrally clustered
objective per player. The nearest objectives still belong to opponents.
The layout definitions live in map_layout.gd and use odd-r offset coordinates;
the engine converts them to axial coordinates.

| Players | Columns × rows | Tiles |
| --- | --- | --- |
| 2 | 9 × 8 | 72 |
| 3 | 11 × 10 | 110 |
| 4 | 12 × 12 | 144 |
| 5 | 13 × 12 | 156 |
| 6 | 14 × 12 | 168 |
| 7 | 15 × 14 | 210 |
| 8 | 16 × 14 | 224 |

Players on larger maps deploy clockwise from the north. Even-numbered maps
are symmetric under 180-degree rotation. Odd-numbered maps have approximate
angular spacing. The closest starting unit of each faction is within one
hex of the other factions' nearest-objective distances; the longer route to
its own claimable objective still encourages an advance across the centre.
For three to six players the closest opposing starting units are at least
four hex steps apart; for seven players they are at least three steps apart.
Eight-player maps are more crowded along the perimeter (two steps), but
all armies start farther from the central objectives. Balance remains provisional. Camera fits the entire board to the battlefield
viewport using both dimensions. Centre resets zoom/pan. Objective rings use
seat colours; labels identify their owner. All online participants should
run the same build.

## Testing
Run `godot --headless -s test.gd` for simulated matches,
`godot --headless -s map_test.gd` for occupancy and objective layout checks,
`godot --headless -s smoke.gd` for camera and scene checks, or
`bash check.sh` on Linux with Godot on PATH for two ENet processes on localhost.
For multi-client checks run `godot --headless -s network_map_test.gd -- --server`
and three guest processes running `godot --headless -s network_map_test.gd`.
Use `--eight` after the argument separator in all eight processes to test
the eight-player map; all peers should print the same MAP_SYNC checksum.
This is a playable prototype. Automatic deployment, simple 3D hexes, token
overlays and revised ability effects. No campaign, bosses, fog, team mode,
matchmaking, art pack or AI opponents. The dice preset is an approximation.
