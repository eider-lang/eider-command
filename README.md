# eider-command

**Command lines for [Eider](https://github.com/eider-lang/eider-lang) programs: describe the flags as a record, and get parsing, help and shell completions.**

[Reference](docs/reference.md) · [Changelog](CHANGELOG.md)

> [!WARNING]
> **Alpha.** The API changes with Eider's minor versions. Subcommands can't be nested yet (`tool remote add`), and completions don't
> suggest values.

- **One record is the whole definition.** Each field is a flag with its type, default and help text. There is no second list to keep in step.
- **Flags people expect.** `--name value`, `--name=value`, `-n value`, `--no-verbose` for a bool, and lists by repeating a flag or with commas.
- **Subcommands are an enum.** Each variant carries its own flags, and a `match` has to handle every command.
- **Every mistake at once.** An unknown flag, a missing value and a value that does not parse are reported together.
- **Shell completions.** It writes completion scripts for Bash, Zsh and Fish.

## Get started

You need [Eider](https://github.com/eider-lang/eider-lang#get-started) 0.11. In a project (`eider new app` makes one):

```sh
eider add command --git https://github.com/eider-lang/eider-command.git --version 0.11.1
```

It prints that the package uses `io`, and grants it in `eider.toml`: `command.arguments()` and `command.report` need it. Then `import command`.

## Examples

### Flags

```rust
import command
import std.env

type Serve = {
    @[command(help = "address to listen on", default = ":8080")] addr: String,
    @[command(short = "w", help = "worker tasks", default = "4")] workers: i64,
    @[command(short = "v", help = "log every request")] verbose: bool,
}

fn main() uses io {
    let r: Result[command.Parsed[Serve], command.Error] = command.parse("serve", "run the server", command.arguments())
    match r {
        Ok(p) => print("listening on {p.opts.addr} with {p.opts.workers} workers")
        Err(e) => env.exit(command.report(e))
    }
}
```

```text
$ eider run main.ei -- --help
Usage: serve [flags] [--] [args...]
run the server

Flags:
      --addr <text>           address to listen on (default :8080)
  -w, --workers <integer>     worker tasks (default 4)
  -v, --verbose               log every request
  -h, --help                  print this help
$ eider run main.ei -- -w 8 --nope --addr
serve: --addr needs a value
serve: unknown flag --nope
try `serve --help`
```

### Subcommands

```rust
import command
import std.env

type ServeFlags = {
    addr: String,
    @[command(short = "w", default = "2")] workers: i64,
}

type MigrateFlags = { steps: Option[i64], dry_run: bool }

type Cmd =
    | @[command(help = "run the server")] Serve(opts: ServeFlags)
    | @[command(help = "apply migrations")] MigrateUp(opts: MigrateFlags)

fn main() uses io {
    let r: Result[command.Parsed[Cmd], command.Error] = command.subcommands("tool", "a tool", command.arguments())
    match r {
        Ok(p) => match p.opts {
            Serve(o) => print("serving on {o.addr}")
            MigrateUp(o) => print("migrating, dry run: {o.dry_run}")
        }
        Err(e) => env.exit(command.report(e))
    }
}
```

```text
$ eider run main.ei -- migrate-up --dry-run
migrating, dry run: true
```

## What is in the box

| Function | What it does |
|---|---|
| `parse` | The flags of a record, and the words that are left |
| `subcommands` | The first word picks a variant of an enum, the rest are its flags |
| `arguments`, `report` | The program's arguments; print an error or the help and give the exit code |
| `completion`, `subcommand_completion`, `parse_shell` | Shell completion scripts |

The [reference](docs/reference.md) has the details, and what changed from `std/cli` of Eider 0.7. To add a field type of your own,
implement `command.Value` for it ([command.ei](command.ei)).

## Limits

Not done yet:

- Nested subcommands (an enum inside an enum, `tool remote add`) and help for them.
- Man page generation.
- A reflective typed configuration record (defaults, TOML, environment, flags; it would depend on eider-toml). eider-lang's `std/config` reads settings from those layers as typed values, but not into a record of your own.
- Completion of values (file names, a fixed set of choices), and `--flag value` suggestions for `Option` enums.

## Development

`sh scripts/test.sh` (it fetches the dependencies and runs every `tests/*.ei` against its `.out`); `sh scripts/version.sh` checks the version files. Tested with the installed toolchain of the same MAJOR.MINOR (`eider`).

## License

Copyright 2026 klxdev. Licensed under the [Apache License, Version 2.0](LICENSE).
