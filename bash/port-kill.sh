# Kill the process(es) listening on a given port
port-kill() {
  if [ -z "$1" ]; then
    echo "Usage: port-kill <port>"
    return 1
  fi
  local pids
  pids=$(lsof -ti:"$1")
  if [ -z "$pids" ]; then
    echo "✅ Port $1 is free — nothing to kill"
    return 0
  fi
  echo "🔪 Killing process(es) on port $1: $(echo "$pids" | tr '\n' ' ')"
  echo "$pids" | xargs kill -9 && echo "✅ Port $1 is now free"
}
portkill() { port-kill "$@"; }
