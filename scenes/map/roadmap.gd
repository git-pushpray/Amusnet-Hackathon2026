extends RefCounted
## Switches for the roadmap template (docs/ROADMAP.md). Every item there has a stub in the scripts,
## marked `ROADMAP <section>`. Anything that would change play is behind a switch here, and they all
## start off, so the game plays exactly as it did before the template.
##
## To build an item: turn its switch on, fill in its stubs (search for its ROADMAP number), test it,
## then delete the switch and its checks and move the item's text into GAME_DESIGN.md.
##
## Stubs that are not built yet print "ROADMAP todo: <id>" once, so a test run shows what is missing.

## TEMPLATE: every stub shows a coloured card with its name where it fires (dominoes.template_card()),
## so the wiring can be seen in play before any art exists. Turn off to hide them.
const TEMPLATE_CARDS := false

## 2.x: each new interaction offers its choice only while its switch is on.
const INTERACTIONS := {
	&"fur_man": true,    # 2.1 Snatch
	&"feeder": true,     # 2.2 Peck
	&"girl": true,       # 2.3 Return
	&"green": true,      # 2.4 Startle
	&"busker": true,     # 2.5 Steal
	&"doorbell": true,   # 2.6 Ring
	&"boy": true,        # 2.7 Drop
	&"junction": true,   # 2.8 Peck
	&"valve": false,     # 2.9 Turn (also needs MOUSE)
	&"roof_snow": true,  # 2.10 Knock
}

# 1.3: the new interactions always use street.pick_target() among themselves and give way to an
# outlined bag, cat or cart. The bag, cat and cart keep their own hand-written rules.
const HAZARDS := true         # 1.5 and 4.x: the hazard registry is checked each frame in _steer()
const LOST_WALNUT := true      # 4.3: decoy pigeons and the lost-walnut tracker in the pigeon chase
const VIGNETTES := true        # 1.6 and 7: a timeout plays a small Ordinary moment
const ESCALATION := true       # 1.7 and 5: destiny props at 10 and 18 consequences
const MOUSE := false           # 6: the mouse sequence replaces the pigeon dropping into the sewer

## 9: sounds the stubs will need. Audio.sfx() warns about a missing name, so add each clip to
## scenes/audio/audio.gd before a stub plays it.
const SOUNDS_NEEDED := {
	&"coin_clink": "2.5 Steal, coin flip",
	&"doorbell": "2.6 Ring",
	&"coffee_splash": "2.4 Startle (no voices)",
	&"snowball_whoosh": "2.7, 4.8",
	&"snowball_thud": "2.7, 4.8",
	&"car_alarm": "2.10 Knock (loop)",
	&"electric_crackle": "2.8, 4.4 (loop)",
	&"zap": "4.4",
	&"cable_snap": "replaces glass_shatter in _snap_power_line()",
	&"smash": "replaces the placeholder in _c_wake_flowerpot()",
	&"steam_hiss": "2.9 (loop)",
	&"valve_creak": "2.9",
	&"pipe_burst": "2.9 Leave",
	&"flush_rumble": "4.9",
	&"anomaly_hum": "4.5",
	&"swarm_wings": "meet_swarm",
	&"mouse_steps": "6",
	&"mouse_squeak": "6",
	&"busker_music": "2.5 (loop that stops on cue)",
}
