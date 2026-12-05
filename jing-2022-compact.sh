#!/bin/bash
set -euo pipefail

# JING — personal GitHub contribution calendar art (2022).
# macOS / Bash / Git; SSH required for publishing.
# Inspired by https://github-art.0labs.dev/
# Archived for transparency; do not rerun against the completed repository.
# Synthetic art commits, not actual development activity.
USERNAME='jingjingyang0803'
REPO='contribution-art-2022'
REMOTE="git@github.com:${USERNAME}/${REPO}.git"
START='2022-05-01'
COUNT=30
PATTERN=(
'1111 111 10001 01110'
'0010 010 11001 10001'
'0010 010 11001 10000'
'0010 010 10101 10111'
'0010 010 10011 10001'
'1010 010 10011 10001'
'0100 111 10001 01110'
)
command -v git >/dev/null || { echo 'Git is required.'; exit 1; }
EMAIL="${GIT_AUTHOR_EMAIL:-$(git config --get user.email || true)}"
NAME=$(git config --get user.name || true)
PIXELS=0
for row in "${PATTERN[@]}"; do
  for ((x=0; x<${#row}; x++)); do
    if [[ ${row:x:1} == 1 ]]; then PIXELS=$((PIXELS+1)); fi
  done
done
printf 'JING | start: %s | pixels: %s | commits: %s\n' "$START" "$PIXELS" "$((PIXELS*COUNT))"
for row in "${PATTERN[@]}"; do printf '%s\n' "$row" | tr '10' '#.'; done
if [[ ${1:-} == --preview ]]; then exit 0; fi
[[ -n "$EMAIL" && -n "$NAME" ]] || { echo 'Configure git user.name and user.email first.'; exit 1; }
[[ ! -e "$REPO" ]] || { echo "Local path already exists: $REPO. Stopping."; exit 1; }
echo "Git author: $NAME <$EMAIL>"
echo "Target: $REMOTE"
echo 'Create this empty GitHub repository first (no README, license or gitignore).'
read -r -p 'Is the email linked to your GitHub account? Type YES to continue: ' answer
[[ "$answer" == YES ]] || exit 0
# Check that the remote is reachable and empty before creating any commits.
refs=$(git ls-remote "$REMOTE")
[[ -z "$refs" ]] || { echo 'Remote is not empty. Stopping to protect existing history.'; exit 1; }
mkdir "$REPO"
cd "$REPO"
git init -q
git symbolic-ref HEAD refs/heads/main
git config --local user.name "$NAME"
git config --local user.email "$EMAIL"
export GIT_AUTHOR_EMAIL="$EMAIL" GIT_COMMITTER_EMAIL="$EMAIL"
git config --local commit.gpgsign false
git remote add origin "$REMOTE"
# Disable local hooks for this isolated art repository only.
mkdir -p .git/art-no-hooks
git config --local core.hooksPath .git/art-no-hooks
for ((x=0; x<${#PATTERN[0]}; x++)); do
  for ((y=0; y<7; y++)); do
    row=${PATTERN[y]}
    [[ ${row:x:1} == 1 ]] || continue
    offset=$((x*7+y))
    day=$(date -j -u -v+${offset}d -f '%Y-%m-%d %H:%M:%S' "$START 12:00:00" '+%Y-%m-%d')
    stamp="${day}T12:00:00+00:00"
    for ((n=1; n<=COUNT; n++)); do
      GIT_AUTHOR_DATE="$stamp" GIT_COMMITTER_DATE="$stamp" git commit -q --allow-empty -m "Contribution art: $day ($n/$COUNT)"
    done
    printf '%s: %s commits\n' "$day" "$COUNT"
  done
done
# README is added by amending the final art commit, without changing its dates or count.
printf '# JING — contribution calendar art\n\nThis repository contains intentionally backdated synthetic Git commits for pixel art. These commits do not represent software development activity.\n' > README.md
git add README.md
last_date=$(git log -1 --format=%aI)
GIT_COMMITTER_DATE="$last_date" git commit -q --amend --no-edit --date="$last_date"
echo "Local commits: $(git rev-list --count HEAD)"
read -r -p 'Type PUSH to publish to GitHub (anything else leaves commits local): ' answer
if [[ "$answer" == PUSH ]]; then
  git push -u origin main
else
  echo "Not pushed. To publish later: cd $REPO && git push -u origin main"
fi
