# Battle presentation

Run the project with Godot 4.8. All multiplayer peers must use the same branch. RPCs now live at the Network child. Preferences are local to user://preferences.cfg.

## Responsibilities

* main.gd assembles the menus, input, match controls and view. match_controller.gd keeps local launch options for rematches. network_manager.gd accepts client commands and broadcasts authoritative snapshots.
* rules.gd owns combat and all match statistics. Keep counters and history inside the state so interrupted reactions roll back automatically. Only the latest 300 entries are replicated. Losses count deaths even if later revived. Withdrawals are excluded. Restored HP includes revival. Overkill and overhealing earn no credit.
* factions.gd owns the roster profiles and guide copy. targeting.gd predicts legal outcomes using shared rules without advancing randomness. Damage shown is before lethal saves, retaliation, overkill caps and hazard rolls.
* board.gd projects hexes. unit_renderer.gd draws tokens and health. Keep token mode available when adding animated models. effects.gd provides status labels for both the token overlay and battle_hud.gd.
* preferences.gd configures display and input. audio_mix.gd creates buses for future tracks. Feedback speed currently changes the record pulse.

## Manual checks

1. Apply windowed, borderless and fullscreen preferences, then restart. Check the options persist. Try the larger battle text and all three UI scales.
2. Launch Crucible practice. Hover a captain, then aim the Projector east. Check three gold hexes. Cancel, then fire. Expand the record with L. Verify damage and names.
3. Try the reaction example. Accept the save and verify the damage appears once. Switch to Dominion and test a push into a hazard.
4. Finish a local game. Compare kills, healing and actual damage against the record. Rematch should start fresh deployment. Return to lobby should restore the previous configuration.
5. Run two peers and finish a match. The host can rematch with connected players. Returning to setup disconnects the session and requires a fresh connection.
