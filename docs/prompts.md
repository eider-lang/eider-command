# Prompts

`command.prompt` asks the person at the terminal. It works on Linux, macOS and Windows, and needs Eider 0.12.6 or newer.

```rust
import command.prompt

let c = prompt.open()
let name = c.text("Name: ")?
```

It uses `io`, `fs` (for a history in a file) and `clock`.

## Questions

| Call | What the person sees, and what you get |
|---|---|
| `c.text("Name: ")?` | one line that can be edited: a `String` |
| `c.password("Password: ")?` | nothing of what is typed: a `String` |
| `c.confirm("Delete it?", Some(false))?` | `Delete it? [y/N]`: a `bool`. The second argument is the answer of Enter alone; with `None` there has to be one |
| `c.choose("Which?", options)?` | a list to go through with the arrows, or to make shorter by typing: the index of the choice |
| `c.key(time.never())?` | the next key, without Enter: `Some(key)`, or `None` when the time was up |

These end with an error when there is no answer. `e.kind` says why: `Interrupted` for Ctrl-C, `UnexpectedEof` for Ctrl-D or the end of the input. Only `key` is different: Ctrl-C and
Ctrl-D are keys there, with the names `ctrl-c` and `ctrl-d`.

**A question that must not be answered by accident:** `c.fresh().confirm(...)` drops what was typed before the question was on the screen.

## A prompt of your own

For a shell, a database client or a chat:

```rust
let h = prompt.history_file("/home/ann/.tool_history".bytes())?
let l = prompt.line("> ").with_history(h).with_completion(words)
while true {
    match c.ask(l)? {
        prompt.Sent(text) => run(text)
        prompt.Interrupted(_) => {}     // Ctrl-C: a new line
        prompt.Stopped(_) => break      // the token or the deadline, below
        prompt.Ended => break           // Ctrl-D, or no more input
    }
}
```

`Interrupted` and `Stopped` have what was typed so far. `line(...).with_text(text)` begins with it again.

**History.** `prompt.history()` ends with the program, `history_file` keeps it in a file, and lets only its owner read that file. A line that begins with a space is not kept, so
that is the way to leave out a secret.

**Completion.** Your function gets the text and the byte that the cursor is before, and says from where on it has words. Words that don't begin with what is there are
left out for you:

```rust
fn words(text: String, at: usize) -> prompt.Choices {
    let from = match strings.rfind(text.slice(0, at), " ") {
        Some(i) => i + 1
        None => 0
    }
    prompt.Choices(from, List[String.from("commit"), String.from("push")])
}
```

**Keys.** `with_keys` changes what a key does. `None` leaves it as it is:

```rust
let l = prompt.line("> ").with_keys(|k| if k.name() == String.from("ctrl-g") { Some(edit.Insert(String.from("git "))) } else { None })
```

| Key | What it does |
|---|---|
| Enter; Alt-Enter or Ctrl-J | sends; a new line in the text |
| arrows, Home, End, Ctrl-A, Ctrl-E | move. In the first and last line, up and down go through the history |
| Ctrl or Alt with left and right, Alt-B, Alt-F | a word to the left or right |
| Ctrl-W, Alt-Backspace; Alt-D | delete a word |
| Ctrl-U; Ctrl-K; Ctrl-Y | delete to the start or the end of the line; put it back |
| Ctrl-_ | undo |
| Ctrl-R | search the history; again: further back; Esc: take it without sending |
| Tab | complete |
| Ctrl-L; Ctrl-Z | clear the screen; stop the program, as elsewhere (not on Windows) |

Shift-Enter is a new line too, in terminals that tell it apart from Enter.

## While a prompt waits

`c.print(text)` writes above the prompt, from any task, and the line stays as it is. A plain `print` would write into it.

`c.until(token)` gives prompts that end when the token is cancelled or its time is up:

```rust
let answer = c.until(task.root_until(time.after_ms(30000))).ask(l)?     // Stopped(what was typed) after 30 seconds
```

## Without a terminal

In a pipe or in CI there is nobody to ask. Prompts read plain lines from the input then, and show nothing; `choose` takes the text of an option or its number,
from 1. `key` is an error. `c.is_live()` tells you which it is.

When only the output goes elsewhere, as in `x=$(tool)`, prompts are shown on the error output.

## Good to know

- One prompt waits at a time.
- Text from elsewhere is shown without its control characters, also in lists. The prompt itself is yours: it can have colours, such as `\x1b[1m> \x1b[0m`.
- The modules below it can be used alone: `command.keys` turns bytes into keys, `command.edit` is the text with its cursor.
