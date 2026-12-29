# bash completion for PROGRAM: `source` it, or save it as PROGRAM in ~/.local/share/bash-completion/completions
_IDENT() {
    local tab=$'\t' line kind='' cur=${COMP_WORDS[COMP_CWORD]}
    COMPREPLY=()
    while IFS= read -r line; do
        if [ -z "$kind" ]; then kind=$line; else COMPREPLY+=("${line%%$tab*}"); fi
    done < <("${COMP_WORDS[0]/#\~/$HOME}" __complete bash ".$cur" "${COMP_WORDS[@]:1:COMP_CWORD-1}" 2>/dev/null)
    [ "$cur" = '=' ] && cur=''
    case $kind in
        :files | :dirs)
            compopt -o filenames 2>/dev/null
            while IFS= read -r line; do COMPREPLY+=("$line"); done < <(compgen "$([ $kind = :dirs ] && echo -d || echo -f)" -- "$cur")
            ;;
    esac
}
complete -F _IDENT PROGRAM
