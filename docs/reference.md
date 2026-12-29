# eider-command: reference

The [README](../README.md) has the introduction and complete examples; the module documentation is at the top of [command.ei](../command.ei).

## From types to a command line

| In your types | On the command line |
|---|---|
| a field | `--name value`, `--name=value`; with a `short` also `-n value`, `-nvalue`, `-n=value`. `max_conns` is `--max-conns` |
| a `bool` | `--verbose`, `--no-verbose`, `--verbose=false`; several short ones together: `-xv` |
| an `Option[T]` | may be left out |
| a `List[T]` | repeated, or separated by commas: `--tag a --tag b,c` |
| an enum with `@[derive(Value)]` | one of its variants, in kebab case |
| anything else without a `default` | required |
| `positional` | an argument, by its place. The last may be a `List`: `<file>...`. Commas do not split it |
| `flatten` | the fields of that record, as if they were written here |
| `subcommand` | an enum: each variant is a command, with nothing, a record of flags, or an enum of commands below it. An `Option` of the enum: the command may be left out |

A value is taken from the command line, else from the environment variable (`env`), else from `default`. An empty variable counts as not set.

After `--`, every word is an argument. `-5` is an argument or a value, not a flag. A value that starts with `--` is written `--name=--value`.

## The keys of `@[command(...)]`

| Key | On | What it does |
|---|---|---|
| `help` | everything | its line in the help |
| `name`, `alias` | everything | another name; more names that also work (comma-separated) |
| `short` | a flag | its letter |
| `default`, `env` | a flag, an argument | the value when it is left out; the variable that is read first |
| `value` | a flag | what stands for the value in the help |
| `hint` | a flag, an argument | what a shell completes it with: `file`, `dir` or `none`. A `String` without a hint is completed with files |
| `section` | a flag | the heading of the help it is listed under |
| `conflicts`, `requires` | a flag, an argument | names (comma-separated) that can't be, or have to be, given with it |
| `count` | a number | how often the flag was given: `-vvv` is 3 |
| `global` | a flag | also taken after the commands below |
| `deprecated` | a flag, a command | still works, and `read` prints a warning with this text |
| `hidden` | everything | works, but is in neither the help nor the completions |
| `details`, `examples` | a command, the program's type | more text for `--help` and the man page |
| `version` | the program's type | what `--version` and `-V` print |
| `positional`, `flatten`, `subcommand` | a field | see above |

`@[check(...)]` of `std.serialization` works on these fields too: `@[command(help = "copies"), check(min = 1, max = 9)] copies: i64`.

## Reading

- `read[T]()` is for `main`: help and version go to stdout with exit code 0, problems to stderr with exit code 2. The program's name is the file's it
  was started as, or `@[command(name)]` on the type.
- `try_read[T]()` returns `Err(command.Error)` in place of ending the program; `report` prints one and gives the exit code.
- `parse_args[T](program, args, env)` reads nothing from the system.
- `parse[T](program, about, args)` keeps words that your type has no place for in `rest`. It takes a record of flags or an enum of commands, and reads no
  environment variables.
- `mistakes[T]()` lists what is wrong with the types themselves. `assert command.mistakes[Serve]().len() == 0` in a test is enough.

A program with commands and none given prints its help, with exit code 0.

## A field type of your own

An enum without payloads: `@[derive(Value)]`; `@[command(name, help)]` on a variant goes to the help and the completions. Another type: `impl command.Value`
with `parse`, `kind` (its name in the help) and `fallback` (any value; it is used after a problem and your program never sees it).

## Completions

`completion_script("tool", shell)` is a few lines that make the shell run `tool __complete ...`, and the functions above answer that. So:

- the program has to be on the PATH (or be typed with its path), and must not print anything before it reads its command line;
- the answers are always those of the installed version.

`completion` and `subcommand_completion` are the names of 0.11.1 for the same function.

## Coming from 0.11.1

Everything that compiled still does, except a `match` on `command.Shell`, which has `PowerShell` now. The texts of the help and the messages changed. A completion script has to be
made once more.
