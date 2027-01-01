# eider-command

**Command lines for [Eider](https://github.com/eider-lang/eider-lang) programs: describe them with types, and get parsing, help, completions and man pages.**

[Reference](docs/reference.md) · [Prompts](docs/prompts.md) · [Changelog](CHANGELOG.md)

> [!WARNING]
> **Alpha.** The API changes with Eider's minor versions.

- **Your types are the whole definition.** A record's fields are the flags and arguments, an enum's variants are the commands. Help, completions and man
  pages come from them too, so there is no second list to keep in step.
- **One line to use it.** `let o: Serve = command.read()` gives you typed values, or prints the help or the problems and ends the program.
- **Commands at any depth.** `tool remote add` is an enum in an enum. A `match` has to handle every command, so none is forgotten.
- **What people expect from a good command line.** `--name value`, `--name=value`, `-n5`, `-xvf file`, `-vvv`, `--no-color`, lists, `--`, and
  global flags that also work after the command.
- **Helpful mistakes.** Every problem is reported at once, with what was probably meant: `unknown flag --fetc; did you mean --fetch?`
- **Prompts.** A line with editing, history and Tab, a yes or no, a password, a choice from a list, single keys: on Linux, macOS and Windows.
- **Completions that know your program.** Bash, Zsh, Fish and PowerShell ask the program itself, so they offer its commands, flags,
  values and files, and can't be out of date.

## Get started

You need [Eider](https://github.com/eider-lang/eider-lang#get-started) 0.12. In a project (`eider new app` makes one):

```sh
eider add command --git https://github.com/eider-lang/eider-command.git --version 0.14.0
```

It prints that the package uses `io`, `clock` and `fs`, and grants them in `eider.toml`: arguments and printing need the first, [prompts](docs/prompts.md) all three. Then `import command`.

## Examples

### Flags and arguments

```rust
import command

@[derive(Value)]
type Format =
    | @[command(help = "for people")] Text
    | @[command(help = "for programs")] Json

@[command(help = "serve a directory", version = "1.2.0")]
type Serve = {
    @[command(positional, hint = "dir", help = "the directory to serve")] root: String,
    @[command(short = "p", default = "8080", env = "SERVE_PORT", help = "port to listen on")] port: u16,
    @[command(short = "f", default = "text", help = "how the log is written")] format: Format,
    @[command(short = "v", count, help = "say more (-vv: everything)")] verbose: i64,
}

fn main() uses io {
    let o: Serve = command.read()
    print("serving {o.root} on port {o.port}")
}
```

```text
$ serve --help
Usage: serve [flags] <root>
serve a directory

Arguments:
  <root>   the directory to serve

Flags:
  -p, --port <integer>   port to listen on (default 8080) (env SERVE_PORT)
  -f, --format <value>   how the log is written (default text)
        text             for people
        json             for programs
  -v, --verbose          say more (-vv: everything)
  -V, --version          print the version
  -h, --help             print this help
$ serve --port x --fromat json
serve: unknown flag --fromat; did you mean --format?
serve: --port: `x` is not an integer of 0 or more
try `serve --help`
```

### Commands

```rust
import command

type Global = { @[command(short = "q", global, help = "print nothing")] quiet: bool }

type Add = {
    @[command(positional)] name: String,
    @[command(positional)] url: String,
}

type Remote =
    | @[command(help = "add a remote")] Add(o: Add)
    | @[command(help = "show the remotes", alias = "ls")] List

type Cmd =
    | @[command(help = "work with remotes")] Remote(c: Remote)
    | @[command(help = "what changed")] Status

@[command(help = "a version control system")]
type Vcs = {
    @[command(flatten)] global: Global,
    @[command(subcommand)] cmd: Cmd,
}

fn main() uses io {
    let v: Vcs = command.read()
    match v.cmd {
        Remote(Add(o)) => print("adding {o.name} at {o.url}")
        Remote(List) => print("origin")
        Status => print("nothing changed")
    }
}
```

```text
$ vcs remote add origin https://example.com/x.git -q
adding origin at https://example.com/x.git
$ vcs remote ad
vcs remote: unknown command ad; did you mean add?
try `vcs remote --help`
```

### Completions

Add a command that prints the script for a shell. `Shell` is a value like any other:

```rust
type Completions = { @[command(positional, help = "bash, zsh, fish or powershell")] shell: command.Shell }

// Completions(o) => io.out(command.completion_script("vcs", o.shell).bytes())
```

The first lines of the script say where your shell wants it. For Bash: `source <(vcs completions bash)`.

### Prompts

```rust
import command.prompt
import std.ioerror

fn main() -> Result[(), ioerror.Error] uses io, fs, clock {
    let c = prompt.open()
    let name = c.text("Project: ")?
    let kind = c.choose("Kind?", List[String.from("service"), String.from("library")])?
    if c.confirm("Make {name}?", Some(true))? { print("made {name}, kind {kind}") }
    Ok(())
}
```

`c.ask(prompt.line("> "))` is a line with a history, completion and your own keys, for a program with a prompt of its own. [Prompts](docs/prompts.md) has the rest.

## What is in the box

| Function | What it does |
|---|---|
| `read`, `try_read` | The program's own command line and environment as your type; `try_read` returns the help or the problems instead of ending the program |
| `parse_args` | The same for words you give it: for tests |
| `parse`, `subcommands`, `arguments`, `report` | The parts, and `parse` keeps the words your type has no place for |
| `completion_script`, `parse_shell` | Completions for Bash, Zsh, Fish and PowerShell |
| `man_pages`, `help_text` | A man page for each command; the help as text |
| `mistakes` | What is wrong with your types, for a test: a name used twice, an argument that is never reached |

`command.prompt` is a module of its own: a program that only reads its command line does not get it.

The [reference](docs/reference.md) has every key of `@[command(...)]`. For a field type of your own, derive or implement `command.Value`.

## Limits

- A program's own code can't add candidates to a completion yet (the branches of a repository, say): only commands, flags, fixed values, files and directories.
- No colors in the help.
- Settings files are not read into the record: `std.config` in Eider reads settings from files, the environment and flags as typed values
  ([#3](https://github.com/eider-lang/eider-command/issues/3)).

## Development

`sh scripts/test.sh` (it runs every `tests/*.ei` against its `.out`, then completes a program in the shells that are installed); `sh scripts/version.sh` checks the version files. Tested with the installed toolchain of the same MAJOR.MINOR (`eider`).

## License

Copyright 2026 klxdev. Licensed under the [Apache License, Version 2.0](LICENSE).
