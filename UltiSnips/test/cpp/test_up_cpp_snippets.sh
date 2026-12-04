#!/usr/bin/env bash
set -euo pipefail

NVIM="/home/linuxbrew/.linuxbrew/bin/nvim.sh" # seu nvim
TESTFILE="a.cpp"
TITLE="NVIMTEST-12345" # título único para a janela do terminal

# cria arquivo
cat >"$TESTFILE" <<'EOF'
#include <stdio.h>

int main(void) {
    return 0;
}
EOF

# abre um xterm rodando nvim, com título conhecido
# OBS: -T define o título da janela, -e executa o comando
xterm -T "$TITLE" \
    -fa "DroidSansM Nerd Font Mono" \
    -fs 23 \
    -e bash -lc "$NVIM -n '$TESTFILE' --cmd 'set nowrap'" &

TERM_PID=$!

# espere a janela aparecer
sleep 1.5

# ative a janela do terminal pelo TÍTULO
xdotool search --sync --onlyvisible --name "$TITLE" windowactivate

WID=$(xdotool search --sync --onlyvisible --name "$TITLE" | head -n1)
wmctrl -i -r "$WID" -b add,fullscreen

# agora mande as teclas para o terminal (que está rodando o nvim)
xdotool key --delay 120 Escape
xdotool type ":2"
xdotool key Return
xdotool key i

xdotool type "up"
xdotool key Tab
xdotool key --delay 120 --clearmodifiers ctrl+k
xdotool key Return

for var in Myvariable{1..5}; do
    xdotool type "$var"
    xdotool key --delay 120 Escape
    xdotool key Home
    xdotool type "ve"
    xdotool key Tab
    xdotool type "up"
    xdotool key Tab
    xdotool key --delay 120 --clearmodifiers ctrl+k
    xdotool key Return
done

# fecha
xdotool key --delay 120 Escape
xdotool type ":wq"
xdotool key Return

# aguarde fechar
wait "$TERM_PID" || true

echo
echo "===== Conteúdo final de $TESTFILE ====="
cat "$TESTFILE"
echo "======================================="
