# Last Survivor

Third-person zombie survival game built in **Godot 4.6**. Guide Marcus Cole through Harven City, rescue survivors, and board the last rescue plane at Harven Airport before time runs out.

## How to Play

1. Open the project in **Godot 4.6+**
2. Press **F5** (main scene: `res://scenes/MainMenu.tscn`)
3. **Play Game** → read the story intro → survive

### Controls

| Input | Action |
|-------|--------|
| **WASD** | Move |
| **Mouse** | Look |
| **Left Click / F / Space** | Shoot (aim with crosshair) |
| **SHOOT** button (HUD) | Fire |
| **E** | Interact |
| **ESC** | Pause |
| **Car** | Find keys → press **E** near sedan |

### Mission Flow

1. **Rescue 2+ survivors** (3 available — one hides in the supply shelter)
2. **Find car keys** and get survivors to the **car**
3. Drive or walk **north** on the main road (ignore the blocked side street)
4. **Defeat the Airport Guard** at the boss arena
5. Pass through the **open gate**, reach the **runway plane**, and board to win

The HUD **checklist** tracks progress: Survivors → Keys → Car → Guard → Plane.

## Level Layout (North = Airport)

```
Spawn → Shelter (supplies) → Car/Keys → T-Junction (go straight) → Boss Arena → Gate → Runway → Plane
```

- **Compass** (top-right): points toward the airport with distance in meters
- **Signs & arrows** along the road mark the correct route

## Project Structure

| Path | Purpose |
|------|---------|
| `scenes/MainMenu.tscn` | Entry point |
| `scenes/Main.tscn` | Gameplay scene |
| `scripts/GameManager.gd` | Missions, timer, win/loss |
| `scripts/city_street_builder.gd` | Level orchestrator |
| `scripts/level/` | Street, airport, wayfinding, boss arena modules |
| `assets/city_kit/` | City environment GLTF props |
| `assets/audio/` | Music and SFX (generated via `tools/generate_audio.py`) |

## Settings

**Main Menu → SETTINGS** or **Pause → SETTINGS**

- Master / Music / SFX volume
- Mouse sensitivity

Saved to `user://settings.save`. Best run saved to `user://best_run.save`.

## Audio Assets

Regenerate placeholder WAV files:

```bash
python tools/generate_audio.py
```

## Engine

- Godot **4.6**
- **Jolt** physics
- **GL Compatibility** renderer
