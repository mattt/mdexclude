# spotlight-privacy

A command-line tool that lists, adds, and removes folders
in the macOS Spotlight Search Privacy list
(System Settings > Spotlight > Search Privacy).

The tool calls the private CoreServices functions
`_MDCopyExclusionList` and `_MDSetExclusion`,
which System Settings uses.
Apple does not document these functions,
so the tool looks them up at run time
and exits with status 3 if this version of macOS does not provide them.
After each change, the tool reads the list back.
It fails if the change is not in the list
or if an unrelated entry disappeared.

## Build

```sh
xcrun swift build -c release
```

The executable is `.build/release/spotlight-privacy`.

## Use

```sh
spotlight-privacy list
spotlight-privacy add ~/Projects/scratch
spotlight-privacy remove ~/Projects/scratch
```

`add` and `remove` take one path to an existing directory.
The path can be relative or start with `~`.
The tool stores the absolute path with symbolic links resolved,
so `/tmp/example` becomes `/private/tmp/example`.
The tool refuses a path whose last component is a symbolic link.

`add` prints `added:` or `already excluded:`,
and `remove` prints `removed:` or `not in the exclusion list:`.
Errors go to standard error.

| Exit status | Meaning |
| ----------- | ------- |
| 0 | Success, including no change |
| 1 | Invalid path, failed call, or failed readback |
| 3 | The CoreServices functions are not available |
| 64 | Invalid command-line arguments |

## Test

```sh
xcrun swift test
```

The tests use an in-memory store and temporary directories.
They do not read or change the live Search Privacy list.
