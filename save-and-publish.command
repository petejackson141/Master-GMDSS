#!/bin/bash
# Master GMDSS - save and publish (Mac version of save-and-publish.bat)
# GitHub Pages updates the live app in about a minute.
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"   # so node, npx and git are found

# Keeps the window open so you can read the result.
finish() { echo; read -r -p "Press Enter to finish. " _; exit "$1"; }
fail() {
  echo
  echo "! $1"
  echo "Copy ALL the text above and send it to Claude."
  finish 1
}
cd "$(dirname "$0")" || fail "Can't find the master-gmdss folder."
echo "Master GMDSS - save and publish"; echo
BR=$(git branch --show-current)
[ "$BR" = "main" ] || fail "STOP: you are on '$BR', not main. Nothing was saved."
# Stop BEFORE saving if GitHub has work this Mac doesn't (e.g. pushed from the
# Windows laptop), so the two copies can't split apart.
git fetch -q origin || fail "Couldn't reach GitHub. Nothing was saved. Check the internet."
BEHIND=$(git rev-list --count "HEAD..origin/main") || fail "Couldn't compare with GitHub. Nothing was saved."
[ "$BEHIND" = "0" ] || fail "GitHub has $BEHIND newer change(s) that this Mac doesn't have. Nothing was saved."
echo "Current app version in sw.js:"
grep "const VERSION" sw.js
echo
echo "REMINDER: if you changed the app, raise VERSION in sw.js first"
echo "(and MG_VERSION in shared/js/app.js), or phones keep the old copy."
echo
read -r -p "Describe the change (or just press Enter): " MSG
MSG="${MSG:-Update $(date '+%d.%m.%Y %H:%M')}"
git add -A || fail "git add failed."
if git diff --cached --quiet; then
  echo "No file changes to save."
else
  git commit -m "$MSG" || fail "git commit failed."
fi
git push origin main || fail "The upload to GitHub failed."
echo
echo "Done. Live in about a minute at:"
echo "https://petejackson141.github.io/Master-GMDSS/"
finish 0
