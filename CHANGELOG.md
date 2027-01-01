# Changelog

eider-command's versions (semver). Before 1.0 the MAJOR.MINOR is the Eider toolchain's it goes
with (`eider` in eider.toml), the PATCH its own.

## 0.14.0

For Eider 0.14: the version and the `eider` series move to 0.14 with the toolchain, and the sources use `private` and `internal` in place of `pub`.
What you can use is the same as in 0.13.

## 0.13.0

For Eider 0.13: the version and the `eider` series move to 0.13 with the toolchain; no source changes.

## 0.12.1

- New: `command.prompt`, for programs that ask (#6). `text`, `password`, `confirm` and `choose` are one call each. `ask(line("> "))` edits a line, also one of
  several rows, with a history (in a file if you want), Ctrl-R, completion with Tab, and your own key bindings. `key` reads one key.
  `print` writes above a prompt that waits, from any task. A prompt can end with a token or a deadline, and can drop what was typed ahead. The terminal is as
  before however the program ends. Linux, macOS and Windows; without a terminal, prompts read plain lines. Needs Eider 0.12.6.
- The package now uses `clock` and `fs` too, for the prompts: a time limit, and a history in a file. When your `eider.toml` lists what it may use,
  `eider fetch` asks for these once: accept with `eider fetch --grant command`.

## 0.12.0

- **Breaking:** `completion` and `subcommand_completion`, the old names of `completion_script`, are gone.
- For Eider 0.12: the version and the `eider` series move to 0.12 with the toolchain.

## 0.11.2

- `command.read()` is all a program needs: its options as your type, from the command line and the environment. `try_read` and `parse_args` are the same for programs
  that handle problems themselves, and for tests.
- Commands at any depth (an enum in an enum), commands without flags, and a record with flags and commands (`subcommand`) (#1).
- Typed arguments (`positional`), flags shared between commands (`flatten`), flags that also work after a command (`global`).
- Enums as values (`@[derive(Value)]`), counted flags (`-vvv`), several short flags together (`-xvf file`), `-n5`, `u8` and `u16`.
- `env`, `alias`, `conflicts`, `requires`, `deprecated`, `hidden`, `section`, `value`, `version`, `details` and `examples` in `@[command(...)]`, and
  `@[check(...)]` of `std.serialization` on a field.
- Messages say what was probably meant: a flag, a command or a value that is nearly right is suggested.
- Completions ask the program, so they know the commands at every depth, the values, and where files and directories go (#4). PowerShell is new.
- `man_pages` makes a man page for each command (#2), `mistakes` checks your types in a test.
- Words are read from left to right: a flag's value is never taken for a flag. An argument that is not UTF-8 is a problem; it was an empty text.

## 0.11.1

- **New address: `https://github.com/eider-lang/eider-command.git`** (it was under `klxdev`; eider-lang#314). A package is known by its address, so change
  every Eider library in your `eider.toml` together, each with `version = "0.11.1"` or later. A project that keeps the old addresses
  stays on 0.11.0, which still works. Nothing else changes.

## 0.11.0

For Eider 0.11: the version and the `eider` series move to 0.11 with the toolchain; no source changes.

## 0.10.0

For Eider 0.10: the version and the `eider` series move to 0.10 with the toolchain; no source changes.

## 0.9.0

For Eider 0.9: the version and the `eider` series move to 0.9 with the toolchain; no source changes.

## 0.8.0

For Eider 0.8: the version and the `eider` series move to 0.8 with the toolchain; no source changes.

## 0.7.1

For Eider 0.7.10. No library change. The tests skip their ThreadSanitizer runs when TSan cannot follow `longjmp` (glibc 2.4x), as they do for a missing runtime; the 0.7.0 section of this file is corrected.

## 0.7.0

First release, for Eider 0.7 (`eider = "0.7"`): `std/cli` of Eider 0.7.2 moved out of std (eider-lang #217).

- The API is std/cli's under the package name: `import command`, `command.parse`, `command.arguments`, `command.report`, `command.Value`, `command.Parsed`, `command.Error`.
- Changed: the attribute is `@[command(...)]` (it was `@[cli(...)]`), and `cli.command` is `command.subcommands`.
- Added: `command.completion[T]` and `command.subcommand_completion[C]` write bash, zsh and fish completion scripts (`command.Shell`, `command.parse_shell`); `tool help <command>` prints a subcommand's usage.
