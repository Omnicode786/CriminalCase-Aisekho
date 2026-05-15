# Casefile: Neon District

**Case 1: The Midnight Gallery Murder**  
A polished Flutter MVP for a mobile-first 2.5D AI detective mystery game.

The player investigates the murder of Adrian Sol, a famous digital artist found dead inside a luxury neon-lit gallery. The playable case includes exploration, clue collection, suspect interrogation, contradiction detection, an investigation board, and a final three-round accusation battle.

## What Is Built

- Flutter game app with mobile-first UI and responsive desktop/web support.
- One complete playable case: **The Midnight Gallery Murder**.
- Navigable 2.5D “gallery dungeon” made of connected investigation rooms.
- Moving detective pawn, glowing exits, route map, parallax atmosphere, rain, fog, neon flicker, and animated clue hotspots.
- Five playable locations:
  - Main Gallery Hall
  - Back Office
  - Security Room
  - Rooftop Exit
  - Detective Board Room
- Four AI-controlled suspects:
  - Victor Hale
  - Mira Vale
  - Rayan Knox
  - Elias Reed
- Nova assistant guidance.
- Fifteen collectible evidence items.
- Evidence inventory with premium clue cards.
- Interrogation chat UI with custom questions and evidence presentation.
- Pressure meter per suspect: Calm, Defensive, Nervous, Panicked, Broken.
- Contradiction detection.
- Investigation board with evidence pins, suspect cards, contradiction badges, and final accusation unlock.
- Final confrontation with three proof rounds:
  - Motive
  - Opportunity
  - Murder method
- Local save/load using `shared_preferences`.
- Optional LLM bridge through an HTTP endpoint.
- Original procedural SVG visual assets and WAV audio assets.

## Important Truth File

The locked case truth is encoded in [lib/src/case_data.dart](lib/src/case_data.dart).

The actual killer is **Victor Hale**.

Core truth:

- Victim: Adrian Sol
- Time of death: 10:15 PM
- Cause of death: blunt force trauma with the metal sculpture base
- Killer: Victor Hale
- Motive: Adrian discovered Victor’s financial fraud
- Killer mistake: Victor’s access card opened the main hall at 10:12 PM
- False suspect: Mira Vale
- Final proof: hidden USB drive containing the fraud report and Victor’s threatening email

The game’s dialogue and referee systems are designed to keep suspect replies inside these locked facts.

## Project Structure

```text
.
├── assets/
│   ├── Animations/
│   ├── Characters/
│   ├── Clues/
│   ├── Environments/
│   ├── Licenses/
│   ├── Music/
│   ├── SFX/
│   └── UI/
├── lib/
│   ├── main.dart
│   └── src/
│       ├── case_data.dart
│       ├── game_audio.dart
│       └── game_controller.dart
├── test/
│   └── game_controller_test.dart
├── tools/
│   └── generate_assets.js
├── web/
│   ├── index.html
│   └── manifest.json
├── LICENSES.txt
├── pubspec.yaml
└── README.md
```

## Requirements

Install Flutter first:

```bash
flutter --version
```

This project was authored as a Flutter app, but Flutter is not installed in the current workspace environment, so dependency resolution and emulator launch must be run on a machine with Flutter installed.

## Run The Game

From the project root:

```bash
flutter pub get
flutter run -d chrome
```

For Android:

```bash
flutter pub get
flutter run -d android
```

For iOS:

```bash
flutter pub get
flutter run -d ios
```

If your local Flutter install asks for platform folders, run:

```bash
flutter create --platforms=android,ios,web,windows,macos,linux .
flutter pub get
flutter run -d chrome
```

That command creates the native Flutter wrapper files while preserving the game source and assets already in this project.

## Gameplay Controls

- Tap glowing evidence hotspots to inspect objects.
- Tap **Collect Evidence** to add a clue to inventory.
- Tap glowing door/exit markers to move through the 2.5D gallery dungeon.
- Use the mini route map in the room header to understand the room graph.
- Open **Evidence** to review collected clue cards.
- Open **Talk** to interrogate suspects.
- Select a suspect, type a custom question, optionally select evidence, then send.
- Present relevant evidence to increase pressure and trigger contradictions.
- Open **Board** to pin evidence to suspect profiles.
- Start **Accuse** after Victor’s alibi contradiction and the core proof chain are found.

## Expected 10-Minute Solve Path

1. Start the case and enter the Main Gallery Hall.
2. Collect early scene clues:
   - Broken Wine Glass
   - Blood Mark Near Sculpture
   - Metal Sculpture Base
   - Victim’s Phone Message
3. New routes unlock after enough scene evidence.
4. Go to the Back Office.
5. Collect:
   - Torn Contract
   - Hidden USB Drive
   - Threatening Email From Victor
6. Go to the Security Room.
7. Collect:
   - Access Card Log
   - CCTV Shadow at 10:12 PM
   - Gallery Blackout Report
   - Deleted CCTV Segment
   - Manual Deletion System Log
8. Interrogate Victor.
9. Ask about his office alibi and present **Access Card Log** or **CCTV Shadow**.
10. Trigger **Contradiction Found: Victor’s Alibi Changed**.
11. Open the Board and review pinned evidence.
12. Start the final accusation.
13. Accuse Victor Hale.
14. Win the argument battle with:
   - Motive: Hidden USB Drive or Threatening Email
   - Opportunity: Access Card Log or CCTV Shadow
   - Method: Metal Sculpture Base or Blood Mark

## AI Architecture

The MVP has a strict local agent architecture in [lib/src/game_controller.dart](lib/src/game_controller.dart):

- **Story Master Agent**
  - Tracks phase, clue progression, room unlocks, finale unlock.
- **Suspect Agent**
  - Generates suspect replies from personality, pressure, question, evidence, memory, and case facts.
- **Clue Agent**
  - Tracks discovered evidence, dependencies, linked suspects, and contradiction records.
- **Referee Agent**
  - Blocks unsafe or impossible dialogue, early confessions, new suspects, new weapons, and prompt leaks.
- **Dialogue Style Agent**
  - Keeps responses short, cinematic, emotional, and in character.

The local system works offline. It is deterministic enough for a hackathon demo but responds to many unexpected custom questions through keyword, evidence, pressure, and memory logic.

## Optional Real LLM Integration

The app can call an external LLM endpoint without changing UI code.

Build or run with:

```bash
flutter run \
  --dart-define=CASEFILE_LLM_ENDPOINT=https://your-server.example.com/casefile \
  --dart-define=CASEFILE_LLM_KEY=your_optional_token
```

Expected endpoint behavior:

- Method: `POST`
- Content-Type: `application/json`
- Request body includes:
  - `agent`
  - `case`
  - `suspectId`
  - `prompt`
- Response should include one of:
  - `reply`
  - `text`
  - `message`

Example response:

```json
{
  "reply": "That log is incomplete. Fine, I stepped out for a minute. That does not mean I killed Adrian."
}
```

Even when a real LLM is connected, the local referee rejects replies that:

- reveal the killer too early
- invent evidence
- add suspects
- introduce new weapons
- break character
- mention prompts or AI systems
- make the case unsolvable

## Asset Generation

All current visual and audio assets are original procedural assets generated for this project.

Regenerate them with:

```bash
node tools/generate_assets.js
```

This creates:

- character portraits and emotional states
- 2.5D environments
- clue icons
- UI panels and badges
- animation plates
- music loops
- sound effects
- license files

No copyrighted game, film, brand, celebrity, or third-party artwork is included.

License details are in:

- [LICENSES.txt](LICENSES.txt)
- [assets/Licenses/LICENSES.txt](assets/Licenses/LICENSES.txt)

## Audio

The app uses generated WAV assets:

- rain ambience
- neon hum
- UI tap
- clue found
- contradiction found
- pressure rise
- final accusation sting
- CCTV static
- gallery footsteps
- message notification
- heartbeat
- noir background music
- interrogation music
- confrontation music
- victory theme

Audio playback is implemented in [lib/src/game_audio.dart](lib/src/game_audio.dart).

## Tests

Run:

```bash
flutter test
```

Included tests verify:

- Victor’s access-log contradiction is detected.
- The final proof chain solves the case only with correct evidence.

## Current Limitation

Because Flutter and Dart are not installed in this execution environment, I could not run:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

The project source, assets, tests, and web scaffold are present. Run the commands above on a Flutter-enabled machine to build and play.

## MVP Status

This is a real playable Flutter MVP, not a static mockup:

- The player moves through connected 2.5D rooms.
- Evidence collection changes progression.
- Suspects remember chat history.
- Pressure changes suspect emotional portraits and dialogue.
- Contradictions unlock through evidence.
- The board supports evidence-to-suspect pinning.
- The final accusation can be won or failed.
- Game progress persists locally.
