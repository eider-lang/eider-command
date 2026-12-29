#!/bin/sh
# Complete tests/shell/tool.ei in the shells that are installed, and check what `command.read` prints and how it
# exits. Called by scripts/test.sh with the compiler as `ei`; prints `ok   shell <name>`, `skip` or `FAIL`.
here=$(cd "$(dirname "$0")/../.." && pwd -P); . "$here/scripts/env.sh"
T=$(mktemp -d) || exit 1; trap 'rm -rf "$T"' EXIT
mkdir "$T/bin" "$T/w" "$T/w/adir"; : > "$T/w/afile"
ei build "$here/tests/shell/tool.ei" -o "$T/bin/my-tool" || exit 1
PATH=$T/bin:$PATH; export PATH; cd "$T/w" || exit 1; fail=0
same() { # <name> <expected> <got>
  if [ "$2" = "$3" ]; then echo "ok   $1"; else fail=1; printf 'FAIL %s\n  expected: %s\n  got:      %s\n' "$1" "$2" "$3"; fi
}
got=$(MY_TOOL_KEY=id my-tool --json remote add x 2>&1; echo $?); same "read: the environment, a warning" "my-tool: --json is deprecated: use --format json
add x Some(\"id\")
0" "$got"
got=$(my-tool remote add 2>/dev/null; echo $?); same "read: a problem goes to stderr, exit 2" 2 "$got"
got=$(my-tool -V; echo $?); same "read: the version" "my-tool 1.0
0" "$got"

if command -v bash >/dev/null; then
  my-tool completions bash > "$T/c.bash"
  # the words as bash splits them; the last is the one being typed
  b() { bash -c '. "$0"; COMP_WORDS=("$@"); COMP_CWORD=$(($# - 1)); _my_tool 2>/dev/null; printf "%s " "${COMPREPLY[@]}"' "$T/c.bash" "$@"; }
  same "bash: commands" "add remove help " "$(b my-tool remote '')"
  same "bash: --format=j" "json " "$(b my-tool --format = j)"
  same "bash: files" "afile " "$(b my-tool remote add -k af)"
  same "bash: directories" "adir " "$(b my-tool remote add --into a)"
else echo "skip bash"; fi

if command -v zsh >/dev/null; then
  my-tool completions zsh > "$T/_my-tool"
  # a terminal of its own, a line, and the tab key
  z() { zsh -f -c '
    zmodload zsh/zpty; zpty z "PS1= TERM=dumb zsh -f -i"
    zpty -w z "unsetopt zle_bracketed_paste; stty -echo cols 200; PS1=; fpath=($1 \$fpath); autoload -Uz compinit; compinit -u -d $1/zc; zstyle \":completion:*\" list-separator =; print REA\\DY"
    zpty -r -m z x "*READY*"; zpty -w -n z "$2"$'"'\\t\\t'"'; sleep 1; zpty -r -t z out ; while zpty -r -t z more; do out+=$more; done; print -r -- "$out"; zpty -d z' zsh "$T" "$1" | sed "s/$(printf '\033')\[[0-9;?]*[A-Za-z]//g" | tr -cd '[:print:]\n'; }
  got=$(z 'my-tool remote '); case $got in *"add"*"add a remote: its name first"*"remove"*) echo "ok   zsh: commands";; *) fail=1; echo "FAIL zsh: commands: $got";; esac
  got=$(z 'my-tool --format=j'); case $got in *--format=json*) echo "ok   zsh: --format=j";; *) fail=1; echo "FAIL zsh: --format=j: $got";; esac
  got=$(z 'my-tool remote add --into a'); case $got in *adir*) echo "ok   zsh: directories";; *) fail=1; echo "FAIL zsh: directories: $got";; esac
else echo "skip zsh"; fi

if command -v fish >/dev/null; then
  my-tool completions fish > "$T/c.fish"
  f() { HOME=$T fish -N -c 'source $argv[1]; complete -C $argv[2]' "$T/c.fish" "$1" | tr '\t\n' '= '; }
  same "fish: commands" "add=add a remote: its name first help=print the help of a command remove=remove a remote " "$(f 'my-tool remote ')"
  same "fish: --format=j" "--format=json=for programs " "$(f 'my-tool --format=j')"
  case $(f 'my-tool remote add -k af') in afile*) echo "ok   fish: files";; *) fail=1; echo "FAIL fish: files: $(f 'my-tool remote add -k af')";; esac
else echo "skip fish"; fi

if command -v pwsh >/dev/null; then
  my-tool completions powershell > "$T/c.ps1"
  p() { pwsh -NoProfile -Command ". '$T/c.ps1'; [System.Management.Automation.CommandCompletion]::CompleteInput('$1', '$1'.Length, \$null).CompletionMatches | ForEach-Object { \$_.CompletionText + '=' + \$_.ToolTip }" | tr '\n' ' '; }
  same "powershell: commands" "add=add a remote: its name first remove=remove a remote help=print the help of a command " "$(p 'my-tool remote ')"
  same "powershell: --f" "--format=how to print " "$(p 'my-tool remote --f')"
else echo "skip powershell"; fi
exit $fail
