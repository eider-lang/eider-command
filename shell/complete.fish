# fish completion for PROGRAM: save it as ~/.config/fish/completions/PROGRAM.fish
function _IDENT_complete
    set -l words (commandline -opc)
    set -l cur (commandline -ct)
    set -l lines ($words[1] __complete fish ".$cur" $words[2..-1] 2>/dev/null)
    test (count $lines) -gt 1; and printf '%s\n' $lines[2..-1]
    set -l start (string match -r -- '^--[^=]*=' "$cur")
    set -l path (string replace -r -- '^--[^=]*=' '' "$cur")
    switch "$lines[1]"
        case :files
            printf '%s\n' "$start"(__fish_complete_path "$path")
        case :dirs
            printf '%s\n' "$start"(__fish_complete_directories "$path")
    end
end
complete -c PROGRAM -f -a '(_IDENT_complete)'
