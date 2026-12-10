# mdexclude

Coding agents write a lot of files.
Each session leaves transcripts, logs, and caches
in a folder such as `~/.claude` or `~/.codex`,
and each worktree holds another copy of a repository and its dependencies.

Spotlight indexes these files, in hidden folders too.
On one Mac, it held about 400,000 entries under `~/.paseo`,
and more than 300,000 of them were in `node_modules` folders.
You will never search for those files,
but every file an agent writes is one more for Spotlight to read.

macOS lets you exclude a folder from Spotlight,
but only by hand, in System Settings > Spotlight > Search Privacy.
The `mdutil` command turns indexing on or off for a whole volume, not for a folder.

mdexclude lists, adds, and removes folders in the Search Privacy list
from the command line, so you or your agent can script it.

## Install

With Homebrew:

```console
brew install mattt/tap/mdexclude
```

Or build from source with Swift 6.0 or later:

```console
git clone https://github.com/mattt/mdexclude.git
cd mdexclude
xcrun swift build -c release
```

The executable is `.build/release/mdexclude`.
Copy it to a folder on your `PATH`.

## Exclude agent folders

Each of these agents keeps its data in one folder:

| Agent | Folder | Contents |
| ----- | ------ | -------- |
| [Claude Code](https://code.claude.com/docs/en/claude-directory) | `~/.claude` | Transcripts, prompt history, file snapshots, caches, and logs |
| [Codex](https://developers.openai.com/codex/app/worktrees) | `~/.codex` | Sessions and worktrees |
| [Gemini CLI](https://google-gemini.github.io/gemini-cli/docs/cli/checkpointing.html) | `~/.gemini` | Checkpoints and their Git snapshots |
| [GitHub Copilot CLI](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-config-dir-reference) | `~/.copilot` | Session history and logs |
| [opencode](https://opencode.ai/docs/troubleshooting/) | `~/.local/share/opencode` | Database and logs |
| [Paseo](https://github.com/getpaseo/paseo) | `~/.paseo` | Worktrees and agent records |

Exclude the folder of each agent that you use:

```console
mdexclude add ~/.claude
mdexclude add ~/.codex
mdexclude add ~/.gemini
mdexclude add ~/.copilot
mdexclude add ~/.local/share/opencode
mdexclude add ~/.paseo
```

`add` fails for a folder that does not exist.
To add only the folders that your Mac has, use a loop:

```sh
for folder in ~/.claude ~/.codex ~/.gemini ~/.copilot ~/.local/share/opencode ~/.paseo; do
  if [ -d "$folder" ]; then mdexclude add "$folder"; fi
done
```

The Claude and Codex desktop apps also keep browser caches and local storage
in `~/Library/Application Support`:

```console
mdexclude add ~/Library/Application\ Support/Claude
mdexclude add ~/Library/Application\ Support/Codex
```

Some worktrees are inside your repositories:
Claude Code, for example, creates them in `.claude/worktrees/`.
The Search Privacy list holds paths, not patterns,
so one entry can't exclude every `node_modules` or `.claude/worktrees` folder.
To cover them, exclude the folder that holds your repositories:

```console
mdexclude add ~/Code
```

Spotlight, Finder search, and `mdfind` find nothing in an excluded folder,
so exclude only the folders that you don't search.

## Manage the list

```console
mdexclude list
mdexclude add ~/Projects/scratch
mdexclude remove ~/Projects/scratch
```

`list` prints each excluded path on its own line.
`add` and `remove` take one path to an existing directory.
The path can be relative or start with `~`.
mdexclude stores the absolute path with symbolic links resolved,
so `/tmp/example` becomes `/private/tmp/example`.
It refuses a path whose last component is a symbolic link.

`add` prints `added:` or `already excluded:`,
and `remove` prints `removed:` or `not in the exclusion list:`.
Errors go to standard error.

| Exit status | Meaning |
| ----------- | ------- |
| 0 | Success, including no change |
| 1 | Invalid path, failed call, or failed readback |
| 3 | The CoreServices functions are not available |
| 64 | Invalid command-line arguments |

## How it works

mdexclude calls the private CoreServices functions
`_MDCopyExclusionList` and `_MDSetExclusion`,
which System Settings uses.
Apple does not document these functions,
so mdexclude looks them up at run time
and exits with status 3 if this version of macOS does not provide them.

After each change, mdexclude reads the list back.
It fails if the change is not in the list
or if an unrelated entry disappeared.

## Development

```console
xcrun swift test
```

The tests use an in-memory store and temporary directories.
They do not read or change the live Search Privacy list.

## License

This project is available under the MIT license.
See the LICENSE file for more info.
