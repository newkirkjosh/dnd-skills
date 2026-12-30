#!/usr/bin/env python3
"""Check that edits to an existing note only added lines to it.

keep_lines.py save NOTE          copy NOTE before the first edit, print the copy's path
keep_lines.py check COPY NOTE    after the last edit, exit 1 if anything but additions changed
keep_lines.py restore COPY NOTE  write the copy back over NOTE
"""
import difflib
import re
import sys
import tempfile

FRONTMATTER = re.compile(rb"\A---\r?\n(?:.*?\n)??---(?:\r?\n|\Z)", re.S)


def only_added(before, after):
    """True if every line of `before` is in `after`, unchanged and in order, and
    every blank line is still next to the line above or below it."""
    a, b = before.splitlines(True), after.splitlines(True)
    if not a:
        return True
    newline = b"\r\n" if b"\r\n" in before else b"\n"
    unended = not a[-1].endswith((b"\n", b"\r"))

    def same(i, j):
        if a[i] == b[j]:
            return True
        # A last line with no newline gains one when text is added after it.
        return unended and i == len(a) - 1 and j < len(b) - 1 and b[j] == a[i] + newline

    # Positions in `b` where the current line of `a` can sit. False marks a blank
    # line that still needs the next line of `a` directly below it.
    row = {}
    for i, line in enumerate(a):
        blank = not line.strip()
        placed = {}
        first_settled = min((j for j, settled in row.items() if settled), default=len(b))
        for j in range(len(b)):
            if not same(i, j):
                continue
            if i == 0:
                placed[j] = j == 0 or not blank
            elif j - 1 in row:
                placed[j] = True
            elif first_settled < j - 1:
                placed[j] = not blank
        if not placed:
            return False
        row = placed
    return any(settled or j == len(b) - 1 for j, settled in row.items())


def problems(before, after):
    block = FRONTMATTER.match(before)
    if block and not after.startswith(block[0]):
        return "The frontmatter changed."
    if not block and FRONTMATTER.match(after):
        return "Frontmatter was added."
    if not only_added(before, after):
        return "Existing lines were removed, changed, moved, or separated from a blank line."
    return ""


def shown(data):
    return [repr(line)[1:] for line in data.splitlines(True)]


def main(argv):
    if len(argv) == 2 and argv[0] == "save":
        with open(argv[1], "rb") as note:
            data = note.read()
        with tempfile.NamedTemporaryFile(prefix="keep-lines-", delete=False) as copy:
            copy.write(data)
        print(copy.name)
        return 0
    if len(argv) == 3 and argv[0] in ("check", "restore"):
        with open(argv[1], "rb") as copy:
            before = copy.read()
        if argv[0] == "restore":
            with open(argv[2], "wb") as note:
                note.write(before)
            print("restored")
            return 0
        with open(argv[2], "rb") as note:
            after = note.read()
        problem = problems(before, after)
        if not problem:
            print("ok: the note was only added to")
            return 0
        print(f"FAIL: {problem}\n- is the saved copy, + is the note now:")
        for line in difflib.unified_diff(shown(before), shown(after), lineterm="", n=2):
            if not line.startswith(("---", "+++")):
                print(line)
        return 1
    print(__doc__, file=sys.stderr)
    return 2


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv[1:]))
    except OSError as error:
        print(error, file=sys.stderr)
        sys.exit(2)
