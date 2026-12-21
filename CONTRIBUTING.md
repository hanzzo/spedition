# Contributing

This is a preserved Objective-C iOS source archive. Useful contributions include
recovering missing original resources, documenting game behavior, and restoring a
reproducible simulator build.

1. Read the [restoration guide](docs/restoration.md) and keep each change focused.
2. Preserve original source copyright notices and verify rights to recovered assets.
3. Run `python3 scripts/check_archive.py` with Python 3.10 or newer.
4. Describe what changed and what you verified. For app changes, state whether an
   actual iOS build and runtime check were possible.

Do not commit signing material, personal Xcode state, build products, or iCloud
placeholders. Avoid sweeping source rewrites before a runnable baseline exists.
The original XCTest template is not a passing test suite, and archive CI does not
verify gameplay.
