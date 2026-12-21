#!/usr/bin/env python3
"""Check the preserved archive; this does not compile or run the iOS app."""

import json
import re
import subprocess
import sys
from pathlib import Path
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parents[1]
KNOWN_MISSING_ASSETS = {
    'Spedition/Images.xcassets/Maps/EUR_BIG_D3.imageset/EUR_BIG_D3.png',
    'Spedition/Images.xcassets/Maps/japan_3.imageset/japan_3.png',
}
FORBIDDEN_SUFFIXES = {
    '.icloud', '.p12', '.mobileprovision', '.pem', '.key', '.pfx',
    '.xcuserstate', '.pyc', '.ipa',
}
FORBIDDEN_DIRECTORIES = {'build', 'DerivedData', 'xcuserdata', '__pycache__', '.venv'}


def main():
    errors = []
    missing_assets = set()
    catalogs = sorted((ROOT / 'Spedition/Images.xcassets').rglob('Contents.json'))
    sources = sorted((ROOT / 'Spedition').glob('*.[mh]'))
    if not catalogs or not sources:
        errors.append('Expected application source and asset catalogs are missing.')

    for catalog in catalogs:
        relative = catalog.relative_to(ROOT).as_posix()
        try:
            data = json.loads(catalog.read_text(encoding='utf-8'))
            if not isinstance(data, dict) or not isinstance(data.get('images', []), list):
                raise ValueError('expected an object with an images array')
            for entry in data.get('images', []):
                if not isinstance(entry, dict):
                    raise ValueError('image entry must be an object')
                filename = entry.get('filename')
                if filename is None:
                    continue  # Empty scale/device slots are valid in Xcode catalogs.
                if not isinstance(filename, str) or not filename or Path(filename).name != filename:
                    raise ValueError('image filename must be a nonempty basename')
                asset = catalog.parent / filename
                if not asset.is_file():
                    missing_assets.add(asset.relative_to(ROOT).as_posix())
        except (OSError, ValueError) as error:
            errors.append(f'{relative}: {error}')

    for asset in sorted(missing_assets - KNOWN_MISSING_ASSETS):
        errors.append(f'Unexpected missing asset: {asset}')
    for asset in sorted(KNOWN_MISSING_ASSETS - missing_assets):
        errors.append(f'Remove stale KNOWN_MISSING_ASSETS entry: {asset}')

    for source in sources:
        for imported in re.findall(r'^\s*#(?:import|include)\s+"([^"]+)"', source.read_text(), re.MULTILINE):
            if not (source.parent / imported).is_file():
                errors.append(f'{source.relative_to(ROOT)}: missing local import {imported}')

    tracked = subprocess.run(
        ['git', '-C', str(ROOT), 'ls-files', '-z'],
        check=True, capture_output=True, text=True,
    ).stdout.split('\0')
    for filename in filter(None, tracked):
        path = Path(filename)
        if path.name == '.DS_Store' or path.suffix in FORBIDDEN_SUFFIXES or any(
            part in FORBIDDEN_DIRECTORIES or part.endswith('.xcarchive') for part in path.parts
        ):
            errors.append(f'Excluded personal/generated/sensitive file is tracked: {filename}')

    # Check inline local Markdown links and images. External URLs and anchors
    # are outside the scope of this offline checker.
    documents = [ROOT / 'README.md', ROOT / 'CONTRIBUTING.md', *sorted((ROOT / 'docs').rglob('*.md'))]
    for document in documents:
        if not document.is_file():
            errors.append(f'Missing document: {document.relative_to(ROOT)}')
            continue
        for target in re.findall(r'\]\(([^)]+)\)', document.read_text()):
            if re.match(r'^[a-zA-Z][a-zA-Z0-9+.-]*:', target) or target.startswith('#'):
                continue
            local = unquote(target.split('#', 1)[0])
            if not (document.parent / local).exists():
                errors.append(f'{document.relative_to(ROOT)}: broken local link {target}')

    for asset in sorted(missing_assets & KNOWN_MISSING_ASSETS):
        print(f'KNOWN MISSING: {asset}')
    if errors:
        for error in errors:
            print(f'ERROR: {error}', file=sys.stderr)
        return 1
    print(f'Archive checks passed: {len(sources)} source files, {len(catalogs)} asset catalogs, '
          f'{len(documents)} documents; {len(missing_assets)} known missing maps.')
    print('This result does not verify an iOS build or gameplay.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
