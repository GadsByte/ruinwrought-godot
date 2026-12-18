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
Equal scores draw. Larger maps expand horizontally, with one sector per pair.
Odd seats have asymmetric access. These are experimental free-for-all layouts.

## Testing
Run `godot --headless -s test.gd` for simulated matches or `bash check.sh`
on Linux with Godot on PATH for two ENet processes on localhost.
This is a playable prototype. Automatic deployment, simple 3D hexes, token
overlays and revised ability effects. No campaign, bosses, fog, team mode,
matchmaking, art pack or AI opponents. The dice preset is an approximation.
