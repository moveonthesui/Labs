#!/bin/bash

# Daily Commit Script for Labs
# Runs at 9 PM daily to commit all changes with meaningful messages

LABS_DIR="/Users/sunilrudrakumar/Documents/moveonsui/Labs"
LOG_FILE="$LABS_DIR/.commit-log.txt"

cd "$LABS_DIR" || exit 1

# Get current date
DATE=$(date +"%Y-%m-%d")
TIME=$(date +"%H:%M")

# Check if there are any changes
if [[ -z $(git status --porcelain) ]]; then
    echo "[$DATE $TIME] No changes to commit" >> "$LOG_FILE"
    exit 0
fi

# Get lists of changed files
ADDED=$(git status --porcelain | grep "^??" | sed 's/^?? //' | head -5)
MODIFIED=$(git status --porcelain | grep "^ M\|^M " | sed 's/^ M //;s/^M  //' | head -5)
DELETED=$(git status --porcelain | grep "^ D\|^D " | sed 's/^ D //;s/^D  //' | head -5)

# Build commit message
COMMIT_MSG="📅 Daily update: $DATE"

# Count changes
ADDED_COUNT=$(git status --porcelain | grep -c "^??")
MODIFIED_COUNT=$(git status --porcelain | grep -c "^ M\|^M ")
DELETED_COUNT=$(git status --porcelain | grep -c "^ D\|^D ")

# Add summary line
SUMMARY=""
[[ $ADDED_COUNT -gt 0 ]] && SUMMARY="$SUMMARY +$ADDED_COUNT new"
[[ $MODIFIED_COUNT -gt 0 ]] && SUMMARY="$SUMMARY ~$MODIFIED_COUNT modified"
[[ $DELETED_COUNT -gt 0 ]] && SUMMARY="$SUMMARY -$DELETED_COUNT deleted"
COMMIT_MSG="$COMMIT_MSG |$SUMMARY"

# Add file details to commit body
BODY=""
if [[ -n "$ADDED" ]]; then
    BODY="$BODY\n\n✨ Added:\n$ADDED"
fi
if [[ -n "$MODIFIED" ]]; then
    BODY="$BODY\n\n📝 Modified:\n$MODIFIED"
fi
if [[ -n "$DELETED" ]]; then
    BODY="$BODY\n\n🗑️ Deleted:\n$DELETED"
fi

# Stage all changes
git add -A

# Commit with message
if [[ -n "$BODY" ]]; then
    git commit -m "$COMMIT_MSG" -m "$(echo -e "$BODY")"
else
    git commit -m "$COMMIT_MSG"
fi

# Push to remote (if configured)
if git remote get-url origin &>/dev/null; then
    git push origin main 2>&1
    echo "[$DATE $TIME] Pushed to GitHub: $COMMIT_MSG" >> "$LOG_FILE"
else
    echo "[$DATE $TIME] Committed locally (no remote): $COMMIT_MSG" >> "$LOG_FILE"
    echo "⚠️  No remote configured. Run: git remote add origin <your-github-url>"
fi

echo "✅ Daily commit complete!"
