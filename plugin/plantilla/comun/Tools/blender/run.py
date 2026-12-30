"""Runs the art tools. Examples, from the folder of the game:

  python Tools/blender/run.py check                      checks every layout (without Blender)
  python Tools/blender/run.py preview --zone Room01      picture of the room with simple shapes
  python Tools/blender/run.py character                  picture and model of the character
  python Tools/blender/run.py sample --zone Room01 --only Table   finish of the character and one object
  python Tools/blender/run.py models --zone Room01       models of the room for Unity

preview, character and sample write to Docs/diseno. Set BLENDER if Blender is not in its usual folder.
"""
import argparse
import os
import pathlib
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import layout as layouts

HERE = pathlib.Path(__file__).resolve().parent


def find_blender():
    chosen = os.environ.get("BLENDER")
    if chosen and pathlib.Path(chosen).is_file():
        return chosen
    base = pathlib.Path(os.environ.get("ProgramFiles", r"C:\Program Files")) / "Blender Foundation"
    found = sorted(base.glob("Blender */blender.exe"), reverse=True)
    preferred = [path for path in found if "5.2" in path.parent.name]
    if not found:
        sys.exit("No encuentro Blender. Instala Blender 5.2 o indica su ruta en la variable BLENDER.")
    return str((preferred or found)[0])


def running(program):
    result = subprocess.run(["tasklist", "/FI", f"IMAGENAME eq {program}", "/NH"], capture_output=True, text=True, errors="replace")
    return program.lower() in result.stdout.lower()


def check(names):
    failed = False
    for name in names:
        problems = layouts.check(layouts.load(name), name)
        failed |= bool(problems)
        print(f"{name}: {'bien' if not problems else str(len(problems)) + ' problemas'}")
        for problem in problems:
            print(f"  - {problem}")
    if failed:
        sys.exit(1)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("action", choices=("check", "preview", "character", "sample", "models"))
    parser.add_argument("--zone", default="")
    parser.add_argument("--only", default="", help="models separated by commas; for sample, one model")
    parser.add_argument("--version", default="v1", help="ending of the picture names, so that rounds can be compared")
    args = parser.parse_args()

    known = layouts.zones()
    if args.zone and args.zone not in known:
        sys.exit(f"No existe la zona {args.zone}. Zonas: {', '.join(known)}")
    if args.action == "check":
        check([args.zone] if args.zone else known)
        return

    zone = args.zone or (known[0] if known else "")
    if args.action != "character":
        if not zone:
            sys.exit("Falta Assets/Art/<zona>/layout.json.")
        check([zone])
    # Two heavy jobs at once make both slow, and the graphics card can run out of memory.
    for program in ("Unity.exe", "blender.exe"):
        if running(program):
            sys.exit(f"{program} está abierto y puede ser de otro proyecto. No lo cierres sin guardar: espera a que termine, "
                     "o guarda ese trabajo y ciérralo. Después repite la orden.")
    command = [find_blender(), "--background", "--factory-startup", "--python-exit-code", "1", "--python", str(HERE / "build.py"),
               "--", args.action, "--zone", zone, "--only", args.only, "--version", args.version]
    sys.exit(subprocess.run(command).returncode)


if __name__ == "__main__":
    main()
