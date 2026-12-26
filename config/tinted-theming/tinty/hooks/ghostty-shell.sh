#!/bin/sh
tty_path=$(tty) || exit 0

emit() {
  if [ -n "$TMUX" ]; then
    printf '\033Ptmux;\033\033]%s\033\033\\\033\\' "$1" > "$tty_path"
  else
    printf '\033]%s\033\\' "$1" > "$tty_path"
  fi
}

reset_ghostty() {
  emit '104'
  emit '110'
  emit '111'
  emit '112'
}

reset_ghostty

if [ "$TINTY_SCHEME_ID" != "base24-ghostty" ]; then
  . "$TINTY_THEME_FILE_PATH"
fi
