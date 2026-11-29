#!/usr/bin/env python3
import re
import sys
from pathlib import Path


DECKS = [
    "01-nix-language.md",
    "02-nix-store.md",
    "03-derivations.md",
    "04-shells.md",
    "05-flakes.md",
    "06-nixpkgs.md",
    "07-nixos.md",
]
SOURCE = re.compile(r"<!-- Source: (\.\./[^# >]+)(?:#[^ >]+)? -->")
IMAGE = re.compile(r"!\[[^]]*]\(([^)]+)\)")


def check_deck(root: Path, name: str) -> int:
    path = root / "slides" / name
    text = path.read_text(encoding="ascii")
    if not text.startswith("---\n") or "marp: true" not in text[:300]:
        raise ValueError(f"{path}: missing Marp frontmatter")

    parts = text.split("\n---\n")
    if len(parts) < 2:
        raise ValueError(f"{path}: no slides found")

    slides = parts[1:]
    for number, slide in enumerate(slides, start=1):
        sources = SOURCE.findall(slide)
        if not sources:
            raise ValueError(f"{path}: slide {number} has no Source comment")
        for source in sources:
            if not (path.parent / source).resolve().is_file():
                raise ValueError(f"{path}: slide {number} source does not exist: {source}")

        for image in IMAGE.findall(slide):
            if image.startswith(("http://", "https://")):
                raise ValueError(f"{path}: slide {number} uses a remote image: {image}")
            if not (path.parent / image).resolve().is_file():
                raise ValueError(f"{path}: slide {number} image does not exist: {image}")

    return len(slides)


def main() -> int:
    root = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
    total = sum(check_deck(root, deck) for deck in DECKS)
    if total != 75:
        raise ValueError(f"expected 75 slides, found {total}")
    print(f"Validated {len(DECKS)} Markdown decks and {total} slides.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
