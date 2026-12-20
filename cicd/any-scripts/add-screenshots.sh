#!/usr/bin/env bash
# Turns each "Screenshot pending" line in the READMEs into a real image
# once the matching file exists in cicd/screenshots/.
set -euo pipefail

cd "$(dirname "$0")/.."
python3 - <<'PY'
import pathlib
import re

pattern = re.compile(r'^_Screenshot pending\._ <!--shot:(.+?)\|(.+?)-->$')
for readme in pathlib.Path('.').rglob('README.md'):
    out, changed = [], False
    for line in readme.read_text().splitlines():
        m = pattern.match(line)
        if m and (readme.parent / m.group(1)).is_file():
            line = f'![{m.group(2)}]({m.group(1)})'
            changed = True
            print(f'added {m.group(1)} to {readme}')
        out.append(line)
    if changed:
        readme.write_text('\n'.join(out) + '\n')
PY
