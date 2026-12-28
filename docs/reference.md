# eider-command: reference

The [README](../README.md) has the introduction and complete examples. The module documentation (`//!` at the top of
[command.ei](../command.ei)) has the details.

Command lines are derived from a record type (clap/cobra-style, with comptime reflection).

- Each field of a record is a flag: `--name value`, `--name=value`, `-n value` (with a `short`), a bool is `--verbose` or `--no-verbose`, an `Option[T]` may be left out, a `List[T]` is repeated or comma-separated, anything else without a default is required. `--help` prints the generated usage.
- Subcommands are an enum whose variants each carry one record of flags; `command.subcommands` takes the first word as the variant (kebab case) and parses the rest against its record. `tool help serve` prints the usage of `serve`, like `tool serve --help`.
- Every problem is reported at once: an unknown flag, a missing value, a value that does not parse, a missing required flag.
- **Shell completions**: `command.completion[Serve]("tool", command.Bash)` (or `Zsh`, `Fish`) is a completion script for a record's flags, `command.subcommand_completion[Cmd](...)` one for subcommands (names with their help, `help <command>`, each command's flags). `command.parse_shell("zsh")` reads a shell name, so a `completions` subcommand is a few lines.
- Pure Eider; the only capability is `io` for `command.arguments()` and `command.report`.

## Coming from `std/cli`

It was `std/cli` in Eider 0.7 and earlier; from 0.7.3 it is this package (eider-lang #217).

Differences from `std/cli`:

- the attribute is `@[command(name, short, help, default)]`, not `@[cli(...)]`: an attribute is found by the name of the package that declares it (`import command`, then `@[command(...)]`, like `@[json(...)]`);
- the function that parses an enum of subcommands is `command.subcommands` (`command.command` would be the package's name twice, and the attribute `command` takes that name).
