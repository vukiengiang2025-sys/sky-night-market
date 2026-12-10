# Sky Night Market

A small, original Godot 4 mobile arcade prototype: guide a cloud-spirit through a fantasy Vietnamese night market, dodge lantern hazards, collect ingredients, and spend earned coins on purely cosmetic companions.

## Run

1. Install Godot 4.3 or newer.
2. Import `project.godot` in Godot, then press **F6/F5** (or run the project).
3. For Android, install the Android build templates/export setup in Godot and configure your signing/application ID before publishing.

## Controls

- Swipe left/right (or use mouse drag) to change lanes.
- Tap during a run to consume one collected ingredient and activate a short shield.
- Tap the pause icon to end the current run and bank the result.
- On the home screen tap Start or Wardrobe. All progress is saved locally.

## Prototype features

- Portrait-first, single-thumb arcade loop with three lanes, increasing hazard speed, three hearts, collectibles, shield, score and saved high score.
- Custom-drawn animated night sky, floating market, lanterns, companion, button pulse, pickup/hit particles and shield ring.
- Cosmetic companion shop using earned coins; no real-money purchases or ads are wired into this prototype.
- Vietnamese UI and accessible high-contrast controls; reduced-motion and localization options remain future work.

## Inspiration and attribution

This prototype is an original implementation informed by broad design patterns seen in public projects, not a merge or copy of their source code or assets. Each project keeps its own license; review it before reusing any code/art/audio.

### Godot / mobile game inspiration

- [kidscancode/circle_jump](https://github.com/kidscancode/circle_jump) — approachable mobile platform-game structure.
- [bahadrkaraca/Mobile-Game](https://github.com/bahadrkaraca/Mobile-Game) — swipe-oriented mobile runner concept.
- [fdezSeb01/Hexa-Roll](https://github.com/fdezSeb01/Hexa-Roll) — one-tap mobile interaction.
- [SnoringCatGames/inner-tube-climber](https://github.com/SnoringCatGames/inner-tube-climber) — readable endless arcade loop (MIT).
- [abarichello/RetroKitty](https://github.com/abarichello/RetroKitty) — friendly casual-game visual direction (MIT).
- [Divya-Darshan/techno-dungeon](https://github.com/Divya-Darshan/techno-dungeon) — distinctive atmosphere in a mobile-first game (MIT).
- [Time7Portal/egg](https://github.com/Time7Portal/egg) — compact Godot mobile-game reference (MIT).
- [tyohanan/Moon-Shooter---2D-game-godot](https://github.com/tyohanan/Moon-Shooter---2D-game-godot) — top-down mobile action reference; no license was listed in search results.
- [dastasoft/ufo-jumper](https://github.com/dastasoft/ufo-jumper) — mobile/web jumping-game reference; verify licensing before reuse.
- [dominic-myb/dara-godot](https://github.com/dominic-myb/dara-godot) and [dominic-myb/the-adventures-of-dara](https://github.com/dominic-myb/the-adventures-of-dara) — folklore-inspired mobile game concepts; verify licensing before reuse.
- [Orlanstein/CoinDashMobile_Godot](https://github.com/Orlanstein/CoinDashMobile_Godot) — mobile coin-collection concept; verify licensing before reuse.
- [Kal-Elx/see-me-drive](https://github.com/Kal-Elx/see-me-drive) — Godot mobile driving project (MIT).
- [fdezSeb01/Hexa-Roll](https://github.com/fdezSeb01/Hexa-Roll) — one-tap Godot mobile game.
- [FIGBERT/sevivon](https://github.com/FIGBERT/sevivon) — mobile Godot game; AGPL-3.0, so do not copy code into this MIT project without a license review.

### Android / Compose interaction and animation references

These are useful UX references, not dependencies in this Godot prototype:

- [MohamedRejeb/Card-Game-Animation](https://github.com/MohamedRejeb/Card-Game-Animation) — Compose animation examples (Apache-2.0).
- [MohamedRejeb/Compose-Interactive-Gamepad](https://github.com/MohamedRejeb/Compose-Interactive-Gamepad) — gesture/controller interaction (Apache-2.0).
- [vlibrovs/2048](https://github.com/vlibrovs/2048) — animated puzzle UI and progression (MIT).
- [RazEini/flappy-bird](https://github.com/RazEini/flappy-bird) — Compose arcade loop and score presentation (MIT).
- [ashrafimostafa/Brick-Blast](https://github.com/ashrafimostafa/Brick-Blast) — arcade game UI and touch play (MIT).
- [DoctorLestrange/SerpentisAndroid](https://github.com/DoctorLestrange/SerpentisAndroid) — offline-first mobile game modes (MIT).
- [aaronoe/ComposeArcade](https://github.com/aaronoe/ComposeArcade) — Compose arcade/puzzle app.
- [joelmora9618/GameworldJEM](https://github.com/joelmora9618/GameworldJEM) — map, collision and sprite-animation architecture (MIT).
- [ahmad-hossain/Clicking-Game](https://github.com/ahmad-hossain/Clicking-Game) — Compose animation reference.
- [Jaskaransingh8427/GameX](https://github.com/Jaskaransingh8427/GameX) — Compose game UI; license marked Other, so do not copy code without review.
- [ALEDEROSEE/GLAB-S13-Animaciones-Compose](https://github.com/ALEDEROSEE/GLAB-S13-Animaciones-Compose) — Compose animation exercises.
- [AshishNagarkoti0522/TicTacToe-Game](https://github.com/AshishNagarkoti0522/TicTacToe-Game) — Lottie-based UI reference; license not specified in search results.
- [farhanhabib01/Candy-Crush-Saga](https://github.com/farhanhabib01/Candy-Crush-Saga) — match-3 progression/animation concept (MIT).
- [michaelarie96/FootballCollisionGame](https://github.com/michaelarie96/FootballCollisionGame) — lane-based avoidance and haptics concept.
- [Shivay00001/meteor_dodge](https://github.com/Shivay00001/meteor_dodge) — dodge-game concept.
- [paulinaurbas/AndroidExercise](https://github.com/paulinaurbas/AndroidExercise) — tilt-controlled arcade idea.
- [CaYatur/Orbo_WearOSGames](https://github.com/CaYatur/Orbo_WearOSGames) — tiny-screen arcade UI patterns (MIT).
- [scovillo/bubble-penetration](https://github.com/scovillo/bubble-penetration) — short-session arcade concept.
- [Maheswara660/Flying-Bird](https://github.com/Maheswara660/Flying-Bird) — cross-platform arcade concept (GPL-3.0; no code copied).
- [kys0ff/OpenArcade](https://github.com/kys0ff/OpenArcade) — Android game-launcher UI, not a game implementation (MIT).
- [michaelarie96/FootballCollisionGame](https://github.com/michaelarie96/FootballCollisionGame) — lane-based dodge concept.

Some search results are small demos, forks, or have no explicit license. Their inclusion is attribution/inspiration only, not endorsement or permission to reuse their code/assets. Search results can change; confirm current repository details and license before any reuse.

## Monetization direction (not implemented)

If the game earns an audience, consider optional rewarded ads and cosmetic-only purchases, with clear consent, age-appropriate settings and a no-ad purchase. Avoid forced ads, pay-to-win upgrades, or claiming revenue is guaranteed. Complete Google Play policy, privacy, testing and store-listing checks before release.

## Status

This is a playable visual prototype, not a finished production game. It has not been built or tested on a device in this environment. Next steps: run and QA in Godot, add sound/accessibility settings, tune difficulty on real phones, create original polished art/audio, then configure Android export and release testing.
