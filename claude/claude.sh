case ":$PATH:" in
  *":/opt/homebrew/bin:"*) ;;
  *) export PATH="/opt/homebrew/bin:$HOME/.bun/bin:$HOME/.local/bin:$PATH" ;;
esac

cl()      { clabox -b def "$@"; }
cl-read() { clabox -b read "$@"; }
cl-root() { clabox -b root "$@"; }
