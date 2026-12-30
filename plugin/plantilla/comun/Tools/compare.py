"""Shows pictures side by side in the browser, so a person can compare them:

  python Tools/compare.py Docs/idea/dibujos/heroe.jpg Docs/diseno/personaje-v1.png

Several pairs can be given one after another. The page is Logs/comparar.html, which Git ignores.
"""
import argparse
import html
import os
import pathlib
import sys
import urllib.parse
import webbrowser

PROJECT = pathlib.Path(__file__).resolve().parents[1]
STYLE = ("body{margin:0;padding:16px;background:#222;color:#eee;font:18px sans-serif}"
         ".pair{display:flex;gap:16px;margin-bottom:24px}figure{flex:1;margin:0}"
         "img{width:100%;max-height:85vh;object-fit:contain;background:#444}")


def figure(picture, folder):
    # A picture on another drive has no relative path.
    try:
        source = urllib.parse.quote(pathlib.Path(os.path.relpath(picture, folder)).as_posix())
    except ValueError:
        source = picture.as_uri()
    name = html.escape(picture.name)
    return f'<figure><img src="{html.escape(source)}" alt="{name}"><figcaption>{name}</figcaption></figure>'


def page(pictures, folder):
    rows = "".join(f'<div class="pair">{figure(left, folder)}{figure(right, folder)}</div>' for left, right in zip(pictures[::2], pictures[1::2]))
    return f'<!doctype html><html lang="es"><meta charset="utf-8"><title>Comparar</title><style>{STYLE}</style><body>{rows}</body></html>'


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("pictures", nargs="+", help="reference and result, in pairs")
    parser.add_argument("--no-open", action="store_true", help="only write the page")
    args = parser.parse_args()
    pictures = [pathlib.Path(name).resolve() for name in args.pictures]
    missing = [str(path) for path in pictures if not path.is_file()]
    if missing:
        sys.exit(f"No existe: {', '.join(missing)}")
    if len(pictures) % 2:
        sys.exit("Las imágenes van de a dos: la referencia y el resultado.")
    target = PROJECT / "Logs" / "comparar.html"
    target.parent.mkdir(exist_ok=True)
    target.write_text(page(pictures, target.parent), encoding="utf-8")
    print("Comparación en Logs/comparar.html")
    if not args.no_open:
        webbrowser.open(target.as_uri())


if __name__ == "__main__":
    main()
