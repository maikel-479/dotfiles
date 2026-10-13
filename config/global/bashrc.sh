export PATH=/home/maikel/.opencode/bin:$PATH
eval -- "$(/run/current-system/sw/bin/starship init bash --print-full-init)"
eval "$(zoxide init --cmd cd bash)"

alias ls=eza
