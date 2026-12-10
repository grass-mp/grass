"""Fail when a tracked file looks like game data by its content, whatever its name.

    python3 -I scripts/check_no_game_data.py            # every file `git ls-files` lists
    python3 -I scripts/check_no_game_data.py PATH...    # only these files

The extension filter in .github/workflows/no-game-data.yml cannot see a renamed file (a texture saved as .bin, an
executable as .txt). This script sniffs the leading bytes of each file for the file signatures of the game's
package and of what can be extracted from it: archives, texture pools, resources, shader containers, SPIR-V,
textures, audio, video, glTF binaries, Windows executables and Xbox disc images. Text formats have no signature and
are left to the extension filter.

Output: one `<path>: <format>` line per hit; exit status 1 when there is at least one. Standard library only.
"""
import os
import subprocess
import sys

# Signatures that sit at the very start of a file: format -> byte strings any of which identifies it.
LEADING = {
    "RPF9 archive": (b"RPF9", b"9FPR"),
    "TTPF texture pool": (b"TTPF",),
    "RAGE resource": (b"RSC7", b"RSC8", b"RSCC"),
    "RAGE page directory": (b"0DRP",),
    "RBF0 tree": (b"RBF0",),
    "XBCH shader container": (b"XBCH",),
    "FSSM shader": (b"FSSM",),
    "DXBC container": (b"DXBC",),
    "SPIR-V module": (b"\x03\x02\x23\x07", b"\x07\x23\x02\x03"),
    "DDS texture": (b"DDS ",),
    "AWC audio bank": (b"ADAT", b"TADA"),
    "Ogg stream": (b"OggS",),
    "Bink 2 video": (b"KB2",),
    "Bink video": (b"BIK",),
    "glTF binary": (b"glTF",),
}

XVD_OFFSET, XVD_MAGIC = 0x200, b"msft-xvd"
SNIFF_BYTES = XVD_OFFSET + len(XVD_MAGIC)


def pe_header_offset(prefix):
    """Where an MZ stub says the PE header starts, or None when `prefix` is not an MZ stub long enough to say."""
    if prefix[:2] != b"MZ" or len(prefix) < 0x40:
        return None
    return int.from_bytes(prefix[0x3C:0x40], "little")


def identify(prefix, pe_tag=b""):
    """The game-data format `prefix` (a file's first bytes) starts like, or None. `pe_tag` is the 4 bytes found at
    the PE header offset, for MZ files."""
    for fmt, signatures in LEADING.items():
        if prefix.startswith(signatures):
            return fmt
    if prefix[XVD_OFFSET:SNIFF_BYTES] == XVD_MAGIC:
        return "XVD image"
    if prefix[:4] == b"RIFF" and prefix[8:12] == b"WAVE":
        return "RIFF WAVE audio"
    if pe_tag == b"PE\0\0" and pe_header_offset(prefix) is not None:
        return "PE executable"
    return None


def sniff(path):
    """The format of the file at `path`, or None. The PE tag is read wherever the stub points, even past the
    sniffed prefix."""
    with open(path, "rb") as stream:
        prefix = stream.read(SNIFF_BYTES)
        start = pe_header_offset(prefix)
        if start is None:
            return identify(prefix)
        if start + 4 <= len(prefix):
            tag = prefix[start:start + 4]
        else:
            stream.seek(start)
            tag = stream.read(4)
        return identify(prefix, tag)


def git_files(root):
    listing = subprocess.run(["git", "ls-files", "-z"], cwd=root, check=True, capture_output=True).stdout
    names = listing.decode("utf-8", "surrogateescape").split("\0")
    return [os.path.join(root, name) for name in names if name]


def scan(paths):
    """[(path, format)] for each regular file among `paths` that looks like game data. Symlinks, submodules and
    files missing from the working tree are skipped."""
    hits = []
    for path in paths:
        if os.path.isfile(path) and not os.path.islink(path):
            fmt = sniff(path)
            if fmt is not None:
                hits.append((path, fmt))
    return hits


def printable(path):
    """`path` relative to the working directory when possible, on one line even if the name holds a newline."""
    try:
        path = os.path.relpath(path)
    except ValueError:  # Windows: a path on another drive
        pass
    return path.replace("\r", "\\r").replace("\n", "\\n")


def main(args):
    hits = scan(args if args else git_files(os.getcwd()))
    for path, fmt in hits:
        print(f"{printable(path)}: {fmt}")
    if not hits:
        return 0
    print(f"{len(hits)} file(s) look like game data. Remove them; see CONTRIBUTING.md.", file=sys.stderr)
    return 1


if __name__ == "__main__":
    try:  # under -I a redirected stdout may use a strict code page; replace what it cannot encode
        sys.stdout.reconfigure(errors="replace")
    except (AttributeError, ValueError, OSError):
        pass
    sys.exit(main(sys.argv[1:]))
