"""Decode every shipped sound and optionally compare the FLAC archive to the game score."""
from pathlib import Path
import hashlib
import sys
import zipfile
import io

sys.path.insert(0, str(Path(__file__).parent / "packages"))
import numpy as np
import soundfile as sf

ROOT = Path(__file__).resolve().parents[1]
AUDIO = ROOT / "assets" / "audio"
RELEASE = ROOT.parent / "LastExposure-build"
TRACKS = ["theme", "afterimage", "chase", "homecoming", "overtime", "callback"]


def decode(source):
    data, rate = sf.read(source, dtype="float32", always_2d=True)
    if rate != 44100 or len(data) < 441 or data.shape[1] not in [1, 2]:
        raise ValueError(f"Unexpected audio format {source}")
    if not np.isfinite(data).all() or (np.max(np.abs(data), axis=0) < .0001).any():
        raise ValueError(f"Non-finite or empty channel {source}")
    return data


def main():
    files = sorted(p for p in AUDIO.iterdir() if p.suffix in {".wav", ".ogg"})
    if len(files) < 110 or len(set(p.stem for p in files)) != len(files):
        raise ValueError("Missing or duplicate cues")
    lengths = {}
    peaks = {}
    full_scale = 0
    for path in files:
        data = decode(path)
        heights = np.abs(data)
        peaks[path.stem] = float(heights.max())
        full_scale += int(np.count_nonzero(heights >= 1))
        lengths[path.stem] = len(data)
        if path.stem in TRACKS + ["side_b"]:
            if data.shape[1] != 2:
                raise ValueError("Mono score file " + path.stem)
            print(path.name, len(data), "frames", round(len(data)/44100, 3), "s")
    if abs(lengths["side_b"]/44100 - 52.103) > .001:
        raise ValueError("Incorrect B-side length")
    high = max(peaks, key=peaks.get)
    print("SOUNDS_OK", len(files), "clips,", round(sum(lengths.values())/44100, 3), "s, highest peak",
          high, round(20*np.log10(peaks[high]), 3), "dBFS, full-scale samples", full_scale)
    if "--album" not in sys.argv:
        return
    folder = RELEASE / "留影 - 游戏原声"
    with zipfile.ZipFile(RELEASE / "留影-原声带-FLAC.zip") as z:
        names = sorted(z.namelist())
        songs = [n for n in names if n.endswith(".flac")]
        if len(names) != 10 or len(songs) != len(TRACKS):
            raise ValueError("Album contents changed")
        for name in names:
            raw = z.read(name)
            if folder.exists() and hashlib.sha256(raw).digest() != hashlib.sha256((folder / Path(name).name).read_bytes()).digest():
                raise ValueError("Incorrect soundtrack file " + name)
            if name not in songs:
                continue
            key = TRACKS[songs.index(name)]
            original = decode(AUDIO / (key + ".ogg"))
            info = sf.info(io.BytesIO(raw))
            copy = decode(io.BytesIO(raw))
            if info.subtype != 'PCM_24' or original.shape != copy.shape:
                raise ValueError("Invalid listening copy " + name)
            # The independent release has added fades. Compare only the body.
            score = np.corrcoef(original[88200:-88200:32].ravel(), copy[88200:-88200:32].ravel())[0, 1]
            if not np.isfinite(score) or score < .94:
                raise ValueError("Wrong music in " + name)
            print("MATCH", key, round(float(score), 6))
    print("ALBUM_VERIFIED", len(songs), "tracks,", round(sum(lengths[k] for k in TRACKS)/44100, 3), "s")


if __name__ == "__main__":
    main()
