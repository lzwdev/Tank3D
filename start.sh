
#!/bin/bash

# =====================================
# CONFIGURATION
# =====================================

PORT=8000
DIR="$(cd "$(dirname "$0")" && pwd)"
PIDFILE="$DIR/.server.pid"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RESET='\033[0m'
BOLD='\033[1m'

# =====================================
# FUNCTIONS
# =====================================

is_running() {
    [ -f "$PIDFILE" ] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null
}

start_server() {
    if is_running; then
        echo -e "${YELLOW}Server läuft bereits!${RESET}"
        return
    fi

    cd "$DIR" || return
    python3 -m http.server "$PORT" --bind 0.0.0.0 > /dev/null 2>&1 &
    echo $! > "$PIDFILE"

    sleep 1

    if is_running; then
        echo -e "${GREEN}✓ Server erfolgreich gestartet!${RESET}"
        echo -e "${CYAN}URL: http://localhost:$PORT${RESET}"
        open "http://localhost:$PORT"
    else
        echo -e "${RED}✗ Server konnte nicht gestartet werden!${RESET}"
        rm -f "$PIDFILE"
    fi
}

stop_server() {
    if is_running; then
        kill "$(cat "$PIDFILE")"
        rm -f "$PIDFILE"
        echo -e "${GREEN}✓ Server wurde gestoppt.${RESET}"
    else
        echo -e "${RED}✗ Server läuft nicht.${RESET}"
        rm -f "$PIDFILE"
    fi
}

show_status() {
    if is_running; then
        echo -e "${GREEN}● ONLINE${RESET}"
        echo -e "${CYAN}http://localhost:$PORT${RESET}"
    else
        echo -e "${RED}● OFFLINE${RESET}"
    fi
}

# =====================================
# MENU
# =====================================

while true; do
    clear

    echo -e "${CYAN}${BOLD}"
    echo "  ╔════════════════════════════════╗"
    echo "  ║       LOCAL WEB SERVER         ║"
    echo "  ╚════════════════════════════════╝"
    echo -e "${RESET}"

    echo -e "  Status: "
    show_status

    echo ""
    echo -e "${GREEN}  [1]${RESET} Server starten"
    echo -e "${RED}  [2]${RESET} Server stoppen"
    echo -e "${YELLOW}  [3]${RESET} Status anzeigen"
    echo -e "${CYAN}  [4]${RESET} Beenden"
    echo ""

    read -p "  Auswahl: " choice

    case "$choice" in
        1)
            start_server
            ;;
        2)
            stop_server
            ;;
        3)
            show_status
            ;;
        4)
            echo -e "${CYAN}Auf Wiedersehen!${RESET}"
            exit 0
            ;;
        *)
            echo -e "${RED}Ungültige Eingabe!${RESET}"
            ;;
    esac

    echo ""
    read -p "Enter drücken, um fortzufahren..."
done
