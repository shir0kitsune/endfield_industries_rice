# Динамическая ширина рамки fastfetch на всю оставшуюся ширину окна Alacritty
fastfetch() {
    local cols=$(tput cols 2>/dev/null || echo 80)
    local box_w=$(( cols - 38 ))
    [ $box_w -lt 38 ] && box_w=38
    local d1=$(printf "─%.0s" $(seq 1 $(( box_w - 25 ))))
    local d2=$(printf "─%.0s" $(seq 1 $(( box_w - 27 ))))
    local d3=$(printf "─%.0s" $(seq 1 $(( box_w - 2 ))))
    local tmp_cfg="/tmp/fastfetch-dyn.jsonc"
    sed -e "s/{D1}/$d1/g" -e "s/{D2}/$d2/g" -e "s/{D3}/$d3/g" "$HOME/.config/fastfetch/config.jsonc" > "$tmp_cfg"
    command fastfetch -c "$tmp_cfg" "$@"
}

[[ $- == *i* ]] && fastfetch


# Тактическое оформление автодополнения и подсветки Zsh (Endfield)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#585858"
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Инициализация промпта Starship
eval "$(starship init zsh)"
# Сворачивание предыдущего промпта в одну строку с ▶ (Transient Prompt)
zle-line-init() {
    emulate -L zsh
    [[ $CONTEXT == start ]] || return 0
    PROMPT="$(starship prompt --terminal-width="$COLUMNS" --keymap="${KEYMAP:-}" --status="$STARSHIP_CMD_STATUS" --pipestatus="${STARSHIP_PIPE_STATUS[*]}" --cmd-duration="${STARSHIP_DURATION:-}" --jobs="$STARSHIP_JOBS_COUNT")"
    zle reset-prompt
}
zle -N zle-line-init

zle-line-finish() {
    PROMPT="%F{#f5c242}//%f "
    RPROMPT=""
    zle reset-prompt
}
zle -N zle-line-finish

TRAPINT() {
    zle && zle-line-finish
    return $(( 128 + $1 ))
}
zle -N zle-line-finish

TRAPINT() {
    zle && zle-line-finish
    return $(( 128 + $1 ))
}
