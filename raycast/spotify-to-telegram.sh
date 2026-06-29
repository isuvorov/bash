#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title Spotify → Telegram
# @raycast.mode silent
# @raycast.icon 🎵
# @raycast.packageName Spotify
# @raycast.description Send currently playing Spotify song to Telegram

# Required: set these in Raycast extension preferences or export in shell profile
# DEFAULT_TELEGRAM_BOT_TOKEN and DEFAULT_TELEGRAM_ADMIN_ID

if [ -z "$DEFAULT_TELEGRAM_BOT_TOKEN" ] || [ -z "$DEFAULT_TELEGRAM_ADMIN_ID" ]; then
  echo "Set DEFAULT_TELEGRAM_BOT_TOKEN and DEFAULT_TELEGRAM_ADMIN_ID env vars"
  exit 1
fi

NAME=$(osascript -e 'tell application "Spotify" to name of current track')
ARTIST=$(osascript -e 'tell application "Spotify" to artist of current track')
SPOTIFY_URI=$(osascript -e 'tell application "Spotify" to spotify url of current track')

if [ -z "$NAME" ]; then
  echo "Nothing is playing in Spotify"
  exit 1
fi

TRACK_ID="${SPOTIFY_URI#spotify:track:}"
URL="https://open.spotify.com/track/${TRACK_ID}"

TEXT="🎵 ${ARTIST} — ${NAME}
${URL}"

RESPONSE=$(curl -s -X POST "https://api.telegram.org/bot${DEFAULT_TELEGRAM_BOT_TOKEN}/sendMessage" \
  -d chat_id="${DEFAULT_TELEGRAM_ADMIN_ID}" \
  --data-urlencode "text=${TEXT}")

if echo "$RESPONSE" | grep -q '"ok":true'; then
  echo "Sent: ${ARTIST} — ${NAME}"
else
  echo "Failed to send to Telegram"
  exit 1
fi
