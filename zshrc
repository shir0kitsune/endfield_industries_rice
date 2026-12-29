[[ $- == *i* ]] && fastfetch


# Тактическое оформление автодополнения и подсветки Zsh (Endfield)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#585858"
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Инициализация промпта Starship
eval "$(starship init zsh)"
