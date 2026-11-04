#!/usr/bin/env python3
"""Update only our block and back up existing content."""
import datetime
import pathlib
import sys

START = '# >>> ubuntu-setup productivity >>>'
END = '# <<< ubuntu-setup productivity <<<'


def update(path, content):
    old = path.read_text() if path.exists() else ''
    block = START + '\n' + content.rstrip() + '\n' + END
    if START in old or END in old:
        if old.count(START) != 1 or old.count(END) != 1 or old.index(END) < old.index(START):
            raise ValueError('Malformed managed block; refusing to change profile')
        left, rest = old.split(START)
        _, right = rest.split(END)
        new = left + block + right
    else:
        new = old + ('\n' if old and not old.endswith('\n') else '') + block + '\n'
    if new == old:
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.exists():
        stamp = datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f')
        path.with_name(path.name + '.backup-setup-' + stamp).write_bytes(path.read_bytes())
    path.write_text(new)


if __name__ == '__main__':
    update(pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2]).read_text())
