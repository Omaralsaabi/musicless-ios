#!/usr/bin/env python3
"""Keep App/Resources/Localizable.xcstrings in step with the code.

The compiler lists every user-facing string in `.stringsdata` files (SWIFT_EMIT_LOC_STRINGS), so
build the app first. The catalog is the only source of translations: this adds keys the code has
and the catalog doesn't, and reports keys without Arabic and keys the code no longer uses. It never
changes or removes a translation. Add the Arabic in Xcode's string catalog editor.

usage: tools/update_strings.py [--build <derived data dir>] [--check]
  --check: write nothing, exit 1 if a key has no Arabic.
"""
import argparse
import glob
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CATALOG = os.path.join(ROOT, 'App', 'Resources', 'Localizable.xcstrings')


def keys_from_build(build):
    keys = set()
    for path in glob.glob(os.path.join(build, '**', 'Musicless.build', '**', '*.stringsdata'), recursive=True):
        with open(path, encoding='utf-8') as handle:
            data = json.load(handle)
        keys.update(item['key'] for item in data.get('tables', {}).get('Localizable', []))
    return keys


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--build', default=os.path.join(ROOT, 'build', 'Build', 'Intermediates.noindex'))
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()

    keys = keys_from_build(args.build)
    if not keys:
        sys.exit('no .stringsdata under %s: build the app first' % args.build)
    with open(CATALOG, encoding='utf-8') as handle:
        catalog = json.load(handle)
    strings = catalog['strings']

    new = sorted(keys - set(strings))
    missing = sorted(k for k in keys if 'ar' not in strings.get(k, {}).get('localizations', {}))
    print('keys %d: new %d, without Arabic %d' % (len(keys), len(new), len(missing)))
    for key in missing:
        print('  without Arabic: %r' % key)
    for key in sorted(set(strings) - keys):
        print('  not used by the code: %r' % key)
    if args.check:
        sys.exit(1 if missing else 0)
    if new:
        for key in new:
            strings[key] = {}
        with open(CATALOG, 'w', encoding='utf-8') as handle:
            json.dump(catalog, handle, ensure_ascii=False, indent=2, sort_keys=True)
            handle.write('\n')
        print('wrote', os.path.relpath(CATALOG, ROOT))


if __name__ == '__main__':
    main()
