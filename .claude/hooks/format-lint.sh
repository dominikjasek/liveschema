#!/bin/bash
# Auto-format files after Claude edits them (PostToolUse hook).
# Lint with ESLint first (it can rewrite code), then Prettier, so the
# formatter always gets the last word. Files excluded by eslint.config.js
# or .prettierignore are skipped by the tools themselves.
#
# Export CLAUDE_HOOK_DEBUG=1 to capture a trace (and the raw tool payload)
# in the debug log below.

if [ -n "$CLAUDE_HOOK_DEBUG" ]; then
  LOG="/tmp/liveschema-format-hook.log"
else
  LOG="/dev/null"
fi

echo "--- run $(date) ---" >> "$LOG"

INPUT=$(cat)
echo "payload: $INPUT" >> "$LOG"
echo "project dir: $CLAUDE_PROJECT_DIR" >> "$LOG"

FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')
echo "target: $FILE_PATH" >> "$LOG"

if [ -z "$FILE_PATH" ]; then
  echo "no file in payload; nothing to do" >> "$LOG"
  exit 0
fi

# Stay within the project tree — ignore edits to scratch files, $HOME
# dotfiles, and anything else outside the checkout.
case "$FILE_PATH" in
  "$CLAUDE_PROJECT_DIR"/*) ;;
  *)
    echo "outside project tree; skipping" >> "$LOG"
    exit 0
    ;;
esac

hash_file() {
  if command -v md5 >/dev/null 2>&1; then
    md5 -q "$1" 2>/dev/null
  else
    shasum "$1" 2>/dev/null | awk '{print $1}'
  fi
}

HASH_BEFORE=$(hash_file "$FILE_PATH")

if ! cd "$CLAUDE_PROJECT_DIR"; then
  echo "could not enter $CLAUDE_PROJECT_DIR; skipping" >> "$LOG"
  exit 0
fi

case "$FILE_PATH" in
  *.js|*.ts|*.vue|*.jsx|*.tsx|*.mjs|*.cjs)
    echo "eslint --fix $FILE_PATH" >> "$LOG"
    npx eslint --fix "$FILE_PATH" >> "$LOG" 2>&1
    ;;
  *)
    echo "eslint skipped (extension not lintable)" >> "$LOG"
    ;;
esac

# --ignore-unknown makes Prettier no-op on types it can't parse rather
# than failing, so this is safe to call on any edited path.
echo "prettier --write $FILE_PATH" >> "$LOG"
npx prettier --write --ignore-unknown "$FILE_PATH" >> "$LOG" 2>&1

HASH_AFTER=$(hash_file "$FILE_PATH")

if [ -n "$HASH_BEFORE" ] && [ "$HASH_BEFORE" != "$HASH_AFTER" ]; then
  echo "contents changed on disk; notifying Claude" >> "$LOG"
  jq -n --arg fp "$FILE_PATH" '{
    hookSpecificOutput: {
      hookEventName: "PostToolUse",
      additionalContext: ($fp + " was reformatted after your edit. Re-Read it before editing again — your cached copy is now stale.")
    }
  }'
else
  echo "no changes on disk" >> "$LOG"
fi

echo "done" >> "$LOG"
exit 0
