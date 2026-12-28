#!/bin/bash
# Double-click this file to present the workshop (Mac).
# It starts the deck's own local server (serve.py), keeps the Mac awake while this window
# is open, and opens the full workshop deck in Chrome.
# On another system:  python3 serve.py   and open the address it prints.
cd "$(dirname "$0")" || exit 1
DECK="en/claude-code-course/workshop.html"
ranges() { curl -sI --max-time 2 "http://localhost:$1/$DECK" | grep -qi '^accept-ranges'; }
taken()  { lsof -nP -iTCP:$1 -sTCP:LISTEN >/dev/null 2>&1; }

PORT=${DECK_PORT:-4190}
for _ in 1 2 3 4 5 6 7 8; do taken $PORT || break; PORT=$((PORT + 1)); done      # a window of this file left open keeps its port: take the next one
if taken $PORT; then echo "Ports 4190 to 4198 are all taken. Close the other deck windows and try again."; read -r -p "Press Enter to close."; exit 1; fi

python3 serve.py $PORT &
SERVER=$!
for _ in 1 2 3 4 5 6 7 8 9 10; do ranges $PORT && break; sleep 0.5; done
if ! ranges $PORT; then echo "The server did not start. Is python3 installed?"; read -r -p "Press Enter to close."; exit 1; fi

caffeinate -dims -w $$ &          # no sleep, no screen dimming, until this window closes
URL="http://localhost:$PORT/$DECK"
[ -n "$DECK_NO_OPEN" ] || open -a "Google Chrome" "$URL" 2>/dev/null || open "$URL"      # DECK_NO_OPEN=1: start the server only (used when testing this file)

echo
echo "Workshop (English):  $URL"
echo
echo "In the deck: arrows or a clicker move, Cmd+K opens the table of contents, F is full screen."
echo "Keep this window open while you present. Close it when you are done."
echo
trap 'kill "$SERVER" 2>/dev/null' EXIT HUP INT TERM      # closing this window stops the server with it
wait "$SERVER"
