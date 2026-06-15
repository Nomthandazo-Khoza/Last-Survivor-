"""Generate placeholder WAV files for Last Survivor Phase 4 audio."""
import math
import random
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent / "assets" / "audio"
RATE = 22050


def write_wav(path: Path, samples: list[int]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(RATE)
        frames = b"".join(struct.pack("<h", max(-32768, min(32767, s))) for s in samples)
        wf.writeframes(frames)


def env_adsr(i: int, total: int, attack: float = 0.05, release: float = 0.35) -> float:
    t = i / max(total - 1, 1)
    if t < attack:
        return t / max(attack, 0.001)
    if t > 1.0 - release:
        return max(0.0, (1.0 - t) / max(release, 0.001))
    return 1.0


def tone(freq: float, duration: float, volume: float = 0.35, decay: bool = True) -> list[int]:
    total = int(RATE * duration)
    out: list[int] = []
    for i in range(total):
        t = i / RATE
        env = (1.0 - t / duration) if decay else env_adsr(i, total)
        sample = volume * env * math.sin(2 * math.pi * freq * t)
        out.append(int(32767 * sample))
    return out


def mix(*tracks: list[int]) -> list[int]:
    length = max(len(t) for t in tracks)
    out = [0] * length
    for track in tracks:
        for i, s in enumerate(track):
            out[i] += s
    return [max(-32768, min(32767, s)) for s in out]


def noise_burst(duration: float, volume: float = 0.25) -> list[int]:
    total = int(RATE * duration)
    out: list[int] = []
    for i in range(total):
        env = env_adsr(i, total, 0.01, 0.5)
        sample = volume * env * (random.random() * 2.0 - 1.0)
        out.append(int(32767 * sample))
    return out


def footstep() -> list[int]:
    return mix(
        noise_burst(0.08, 0.18),
        tone(90, 0.1, 0.12),
    )


def swing_whoosh() -> list[int]:
    total = int(RATE * 0.18)
    out: list[int] = []
    for i in range(total):
        t = i / RATE
        env = env_adsr(i, total, 0.02, 0.6)
        freq = 400 + t * 1200
        sample = 0.2 * env * math.sin(2 * math.pi * freq * t)
        sample += 0.08 * env * (random.random() * 2 - 1)
        out.append(int(32767 * sample))
    return out


def gunshot() -> list[int]:
    return mix(
        noise_burst(0.07, 0.5),
        tone(75, 0.18, 0.38),
        tone(210, 0.05, 0.22),
    )


def hit_metal() -> list[int]:
    return mix(
        noise_burst(0.06, 0.35),
        tone(220, 0.12, 0.25),
        tone(440, 0.08, 0.15),
    )


def zombie_groan() -> list[int]:
    total = int(RATE * 0.9)
    out: list[int] = []
    for i in range(total):
        t = i / RATE
        env = env_adsr(i, total, 0.1, 0.45)
        freq = 95 + 25 * math.sin(t * 8)
        sample = 0.35 * env * math.sin(2 * math.pi * freq * t)
        sample += 0.1 * env * (random.random() * 2 - 1)
        out.append(int(32767 * sample))
    return out


def rescue_chime() -> list[int]:
  return mix(
      tone(523, 0.15, 0.2, False),
      tone(659, 0.15, 0.2, False),
      tone(784, 0.25, 0.22, False),
  )


def pickup_ding() -> list[int]:
    return mix(tone(880, 0.12, 0.25), tone(1320, 0.18, 0.18))


def heal_tone() -> list[int]:
    return mix(tone(392, 0.2, 0.2, False), tone(523, 0.35, 0.22, False))


def ui_click() -> list[int]:
    return tone(1200, 0.04, 0.15)


def win_sting() -> list[int]:
    notes = [523, 659, 784, 1047]
    out: list[int] = []
    for freq in notes:
        out = mix(out, tone(freq, 0.22, 0.22, False))
    return out


def death_sting() -> list[int]:
    return mix(tone(220, 0.5, 0.3), tone(165, 0.7, 0.25))


def ambient_loop(duration: float, base_freq: float, volume: float) -> list[int]:
    total = int(RATE * duration)
    out: list[int] = []
    for i in range(total):
        t = i / RATE
        env = 0.85 + 0.15 * math.sin(t * 0.5)
        sample = volume * env * math.sin(2 * math.pi * base_freq * t)
        sample += 0.04 * volume * math.sin(2 * math.pi * base_freq * 1.5 * t)
        sample += 0.02 * volume * (random.random() * 2 - 1)
        out.append(int(32767 * sample))
    return out


def gameplay_loop(duration: float = 6.0) -> list[int]:
    total = int(RATE * duration)
    out: list[int] = []
    for i in range(total):
        t = i / RATE
        pulse = 0.5 + 0.5 * math.sin(t * 1.2)
        sample = 0.12 * pulse * math.sin(2 * math.pi * 55 * t)
        sample += 0.08 * math.sin(2 * math.pi * 82 * t + math.sin(t * 0.7))
        sample += 0.05 * (random.random() * 2 - 1) * pulse
        out.append(int(32767 * sample))
    return out


def chase_layer(duration: float = 4.0) -> list[int]:
    total = int(RATE * duration)
    out: list[int] = []
    for i in range(total):
        t = i / RATE
        pulse = 0.5 + 0.5 * math.sin(t * 3.5)
        sample = 0.1 * pulse * math.sin(2 * math.pi * 110 * t)
        sample += 0.06 * math.sin(2 * math.pi * 165 * t)
        out.append(int(32767 * sample))
    return out


def airport_drone(duration: float = 4.0) -> list[int]:
    total = int(RATE * duration)
    out: list[int] = []
    for i in range(total):
        t = i / RATE
        sample = 0.14 * math.sin(2 * math.pi * 48 * t)
        sample += 0.08 * math.sin(2 * math.pi * 72 * t)
        sample += 0.05 * (random.random() * 2 - 1)
        out.append(int(32767 * sample))
    return out


def main() -> None:
    sfx = ROOT / "sfx"
    music = ROOT / "music"

    write_wav(sfx / "footstep.wav", footstep())
    write_wav(sfx / "swing.wav", swing_whoosh())
    write_wav(sfx / "gunshot.wav", gunshot())
    write_wav(sfx / "hit.wav", hit_metal())
    write_wav(sfx / "miss.wav", swing_whoosh())
    write_wav(sfx / "zombie_groan.wav", zombie_groan())
    write_wav(sfx / "zombie_attack.wav", mix(zombie_groan(), noise_burst(0.15, 0.2)))
    write_wav(sfx / "rescue.wav", rescue_chime())
    write_wav(sfx / "pickup_keys.wav", pickup_ding())
    write_wav(sfx / "medkit.wav", heal_tone())
    write_wav(sfx / "damage_grunt.wav", mix(tone(140, 0.2, 0.25), noise_burst(0.1, 0.15)))
    write_wav(sfx / "ui_click.wav", ui_click())
    write_wav(sfx / "win_sting.wav", win_sting())
    write_wav(sfx / "death_sting.wav", death_sting())

    write_wav(music / "menu_loop.wav", ambient_loop(8.0, 65, 0.18))
    write_wav(music / "gameplay_loop.wav", gameplay_loop(8.0))
    write_wav(music / "chase_layer.wav", chase_layer(4.0))
    write_wav(music / "airport_drone.wav", airport_drone(4.0))

    print(f"Generated audio in {ROOT}")


if __name__ == "__main__":
    main()
