# Start the Omega Deck writing session on the console at boot.
if [ -z "${SSH_CONNECTION:-}" ] && [ "$(tty)" = /dev/tty1 ]; then
  exec /usr/local/bin/omega-journal-session
fi
