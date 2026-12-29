#compdef PROGRAM
# zsh completion for PROGRAM: save it as _PROGRAM in a directory of your fpath, or `source` it after compinit
_IDENT() {
    local tab=$'\t' line kind=''
    local -a items
    while IFS= read -r line; do
        if [[ -z $kind ]]; then kind=$line; else items+=("${${line%%$tab*}//:/\\:}:${line#*$tab}"); fi
    done < <("${${(Q)words[1]}/#\~/$HOME}" __complete zsh ".${(Q)words[CURRENT]}" "${(@Q)words[2,CURRENT-1]}" 2>/dev/null)
    (( $#items )) && _describe -t values PROGRAM items
    [[ $kind == :none ]] && return
    [[ ${words[CURRENT]} == --*=* ]] && compset -P '*='
    if [[ $kind == :dirs ]]; then _files -/; else _files; fi
}
if [ "$funcstack[1]" = "_IDENT" ]; then
    _IDENT "$@"
else
    compdef _IDENT PROGRAM
fi
