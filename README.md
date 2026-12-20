# Ruinwrought | GDD 0.10 alignment branch

Open project.godot in Godot 4.8 and press F5. Standard six-unit armies and classic dice are selected initially. Expanded adds a fourth infantry unit, a Specialist and a faction Ranger (nine units total). Gallows uses ranged infantry. Fixed and bounded modes, Brace, Delay, Breaker and later factions are experimental. Secondary rolls use dice in every mode.

Choose Local Play or Online Play. Toggle Time Victory and choose its round limit, Objective Victory and online reaction seconds. Skirmish is always enabled. Before battle each seat selects Line, Guard or Flank, or clicks a unit and then a highlighted start slot to move or swap. Lock hands off to the next seat. Deployment is visible. Initiative uses d6 with ties rerolled and first seat rotates.

Select a ready unit and click highlighted tiles. Attack is melee for the Projector. Arc replaces it and targets a facing. Claim on your own unused objective before other actions. Click a green hex to choose a reward recipient, accept a rescue or evade. Decline skips an optional reaction. Local play has no timer. Online expiry declines. Hold your own objective continuously with the same unit over three round ends to win if enabled. Concede twice to confirm during battle. Leave disconnects the session.

Host via ENet UDP 24568 and join by reachable IP on a trusted network. The host sets armies. All peers need the same build. Disconnect ends the room. A conceding host must remain connected in FFA. No discovery, reconnect, private deployment, fog or bosses yet.

Run godot --headless --editor --quit then godot --headless -s SCRIPT for gdd_test.gd, map_test.gd, smoke.gd and test.gd. Run bash check.sh for a two-peer localhost probe. For Windows install matching export templates and use the Windows Desktop preset.

Before formations the host rolls each objective from 1–5. Duels use columns 3–7 on the far central row. Larger games use available central tiles near the seat's objective anchor. Each seat places one hazard per pass for two passes on open green tiles in the middle four rows. Deployment slots are reserved.

## Factions and Test Battle
Choose Verdigris Crucible or Ossuary Dominion, inspect any of the six roles, and launch a solo round-four exercise. Opponents remain stationary. End activations to cycle through the friendly roster. Reset restores limited powers and the original position. Try reaction resets the board and triggers a rescue or evasion prompt. Factions returns to the last unit page.
