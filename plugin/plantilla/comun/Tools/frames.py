"""Takes pictures out of a reference video, because the assistant cannot watch the video itself. It needs ffmpeg.

  python Tools/frames.py video.mp4                          24 pictures spread over the whole video, and one sheet with all
  python Tools/frames.py video.mp4 --at 12.5 --seconds 2    8 pictures per second of one moment, to study the movement

They go to Docs/idea/videos/fotogramas/<video>, which Git ignores. Set FFMPEG if ffmpeg is not in the PATH.
"""
import argparse
import os
import pathlib
import re
import shutil
import subprocess
import sys

PROJECT = pathlib.Path(__file__).resolve().parents[1]
FRAMES = PROJECT / "Docs" / "idea" / "videos" / "fotogramas"
OVERVIEW = 24
PER_SECOND = 8
LONGEST_MOMENT = 6


def find_ffmpeg():
    found = os.environ.get("FFMPEG") or shutil.which("ffmpeg")
    if not found or not pathlib.Path(found).is_file():
        sys.exit("Falta ffmpeg, que solo hace falta para usar un video de referencia. La skill preparar explica cómo instalarlo.")
    return found


def duration(ffmpeg, video):
    """Seconds of the video. ffmpeg writes them even when it is given no output, so ffprobe is not needed."""
    text = subprocess.run([ffmpeg, "-hide_banner", "-i", str(video)], capture_output=True, text=True, encoding="utf-8", errors="replace").stderr
    found = re.search(r"Duration: (\d+):(\d+):(\d+(?:\.\d+)?)", text)
    if not found or " Video: " not in text:
        sys.exit("No puedo leer este archivo como video.")
    hours, minutes, seconds = found.groups()
    return int(hours) * 3600 + int(minutes) * 60 + float(seconds)


def extract(ffmpeg, folder, prefix, source, filters):
    """Writes <prefix>-01.png and so on, and a sheet. Pictures of an older run with the same prefix are replaced."""
    folder.mkdir(parents=True, exist_ok=True)
    for old in folder.glob(f"{prefix}-*.png"):
        old.unlink()

    def run(*arguments):
        result = subprocess.run([ffmpeg, "-hide_banner", "-loglevel", "error", "-y", *arguments], capture_output=True, text=True, encoding="utf-8", errors="replace")
        if result.returncode != 0:
            sys.exit(f"ffmpeg falló: {result.stderr.strip()[-400:]}")
    run(*source, "-an", "-vf", filters, str(folder / f"{prefix}-%02d.png"))
    pictures = sorted(folder.glob(f"{prefix}-*.png"))
    if not pictures:
        sys.exit("No salió ningún fotograma. Revisa el momento pedido.")
    rows = -(-len(pictures) // 4)
    run("-i", str(folder / f"{prefix}-%02d.png"), "-vf", f"scale=480:-2,tile=4x{rows}:padding=6", "-frames:v", "1", "-update", "1", str(folder / f"{prefix}-hoja.png"))
    return pictures


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("video")
    parser.add_argument("--at", type=float, help="second where the moment starts")
    parser.add_argument("--seconds", type=float, default=2, help=f"length of the moment, at most {LONGEST_MOMENT}")
    args = parser.parse_args()
    video = pathlib.Path(args.video).resolve()
    if not video.is_file():
        sys.exit(f"No existe: {args.video}")
    ffmpeg = find_ffmpeg()
    total = duration(ffmpeg, video)
    folder = FRAMES / (re.sub(r"[^\w-]+", "-", video.stem).strip("-") or "video")
    size = "scale='min(1280,iw)':-2"
    if args.at is None:
        prefix = "vista"
        pictures = extract(ffmpeg, folder, prefix, ["-i", str(video)], f"fps={OVERVIEW}/{max(total, 0.1):.3f},{size}")
    else:
        if not 0 <= args.at < total or not 0 < args.seconds <= LONGEST_MOMENT:
            sys.exit(f"El video dura {total:.1f} segundos y un momento puede durar hasta {LONGEST_MOMENT}.")
        prefix = f"momento-{args.at:06.1f}".replace(".", "_")
        pictures = extract(ffmpeg, folder, prefix, ["-ss", str(args.at), "-t", str(args.seconds), "-i", str(video)], f"fps={PER_SECOND},{size}")
    print(f"Video de {total:.1f} segundos. {len(pictures)} fotogramas y {prefix}-hoja.png en {folder.relative_to(PROJECT).as_posix()}")


if __name__ == "__main__":
    main()
