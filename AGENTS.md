# Agent instructions

Read [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md) before planning or changing the game. It is the repository's game design reference, converted from the team's uploaded DOCX. Keep implementation choices consistent with it and update the document when the team changes the design.

## Core constraints

- Build a 2D, choice-driven adventure about a walnut moving through a city. The player pursues it as a crow and, during the sewer sequence, a mouse.
- Tell the story through animation, environment, character behavior, music, and sound. Gameplay has no dialogue, narration, or explanatory text, apart from short choice labels in the choice ring.
- Support three city destinies: Apocalypse, Ordinary, and Miracle. Let small optional interactions combine to influence later events. Do not assign a fixed good or bad outcome to every interaction, or expose a numeric morality score. Decisions use the timed choice ring, and the HUD ring shows destiny progress.
- Mark the walnut and nearby optional interactions with a flashing white outline. Make hazards visible or audible so players can react.
- Keep animal transitions independent of city destiny. The crow-to-mouse and mouse-to-crow camera transitions should not lock an ending.
- Allow premature run endings from hazards or losing the walnut. Present them with brief, stylized animations and a reset, without realistic injury.
- Reuse the same rooftop camera composition and crow animation for all three successful endings; vary the city panorama to show each destiny.
- Respect the 36-hour hackathon scope: two playable animals, three main environments, about five or six meaningful interactions, and two or three polished premature endings first. Reuse locations and assets; avoid a dialogue system, NPC backstories, and a complex city simulation.

The design document contains example routes and decisions. Treat them as the source for narrative intent; keep any new mechanics or story changes aligned with the team's current direction.
