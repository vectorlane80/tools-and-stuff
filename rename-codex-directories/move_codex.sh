#!/bin/bash

set -euo pipefail

CODEX_HOME="${HOME}/.codex"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="${HOME}/.codex-backup-${TIMESTAMP}"
EDIT_DIR="${HOME}/.codex-edit-${TIMESTAMP}"
LIVE_BACKUP_DIR="${HOME}/.codex-original-${TIMESTAMP}"
FILE_LIST="${HOME}/codex-files-with-old-path-${TIMESTAMP}.txt"

count_files_containing() {
  local needle="$1"
  local root="$2"

  grep -R -l -- "${needle}" "${root}" | wc -l | tr -d ' '
}

echo "Codex Workspace Rebind Utility"
echo "--------------------------------"
echo

echo "Before continuing, fully quit Codex so it cannot write new thread data"
echo "while this utility copies and swaps ${CODEX_HOME}."
echo
read -r -p "Is Codex fully quit? (y/N): " CODEX_QUIT

if [[ ! "${CODEX_QUIT}" =~ ^[Yy]$ ]]; then
  echo "Cancelled. Quit Codex and run this utility again."
  exit 1
fi

if pgrep -f 'Codex' >/dev/null 2>&1; then
  echo "Codex still appears to be running. Quit Codex and run this utility again."
  exit 1
fi

read -r -p "Enter OLD repo path: " OLD
read -r -p "Enter NEW repo path: " NEW

if [[ -z "${OLD}" || -z "${NEW}" ]]; then
  echo "Old path and new path are both required."
  exit 1
fi

if [[ ! -d "${CODEX_HOME}" ]]; then
  echo "Codex home not found at: ${CODEX_HOME}"
  exit 1
fi

echo
echo "Old path: ${OLD}"
echo "New path: ${NEW}"
echo
read -r -p "Proceed? (y/N): " CONFIRM

if [[ ! "${CONFIRM}" =~ ^[Yy]$ ]]; then
  echo "Cancelled."
  exit 0
fi

echo
echo "1) Backing up current live Codex store..."
cp -R "${CODEX_HOME}" "${BACKUP_DIR}"
echo "   Backup created: ${BACKUP_DIR}"

echo
echo "2) Creating editable working copy..."
cp -R "${CODEX_HOME}" "${EDIT_DIR}"
echo "   Edit copy created: ${EDIT_DIR}"

echo
echo "3) Finding files that contain the old path..."
grep -R -l -- "${OLD}" "${EDIT_DIR}" > "${FILE_LIST}" || true

MATCH_COUNT="$(wc -l < "${FILE_LIST}" | tr -d ' ')"
echo "   Matching files: ${MATCH_COUNT}"

if [[ "${MATCH_COUNT}" == "0" ]]; then
  echo "No files found containing the old path."
  echo "Nothing changed."
  exit 1
fi

echo
echo "4) Replacing old path with new path..."
while read -r f; do
  [[ -z "${f}" ]] && continue
  OLD_PATH="${OLD}" NEW_PATH="${NEW}" perl -0pi -e 's/\Q$ENV{OLD_PATH}\E/$ENV{NEW_PATH}/g' "${f}"
done < "${FILE_LIST}"

echo
echo "5) Validating replacement..."
REMAINING_OLD="$(count_files_containing "${OLD}" "${EDIT_DIR}" || true)"
NEW_COUNT="$(count_files_containing "${NEW}" "${EDIT_DIR}" || true)"

echo "   Files still containing OLD path: ${REMAINING_OLD}"
echo "   Files containing NEW path: ${NEW_COUNT}"

if [[ "${NEW_COUNT}" -lt "${MATCH_COUNT}" ]]; then
  echo
  echo "Replacement validation failed: fewer files contain the new path than the old path matched before editing."
  echo "Edited copy was not promoted to live."
  echo "Review the editable copy before retrying:"
  echo "  ${EDIT_DIR}"
  exit 1
fi

if [[ "${NEW}" == *"${OLD}"* ]]; then
  echo "   Note: NEW path contains OLD path, so remaining OLD-path matches are expected."
elif [[ "${REMAINING_OLD}" != "0" ]]; then
  echo
  echo "Warning: some files still contain the old path."
  echo "Review this file list:"
  echo "  ${FILE_LIST}"
  read -r -p "Continue anyway and promote edited store to live? (y/N): " FORCE_CONTINUE
  if [[ ! "${FORCE_CONTINUE}" =~ ^[Yy]$ ]]; then
    echo "Cancelled before live swap."
    exit 1
  fi
fi

echo
echo "6) Moving current live store aside..."
mv "${CODEX_HOME}" "${LIVE_BACKUP_DIR}"
echo "   Previous live store moved to: ${LIVE_BACKUP_DIR}"

echo
echo "7) Promoting edited store to live..."
mv "${EDIT_DIR}" "${CODEX_HOME}"

echo
echo "Done."
echo
echo "New live Codex store: ${CODEX_HOME}"
echo "Original live rollback copy: ${LIVE_BACKUP_DIR}"
echo "Initial backup copy: ${BACKUP_DIR}"
echo "Matched file list: ${FILE_LIST}"
echo
echo "Next steps:"
echo "  1. Fully restart the Codex desktop app"
echo "  2. Open the repo at: ${NEW}"
echo "  3. Run: codex resume --all"
echo
echo "Rollback command if needed:"
echo "  rm -rf \"${CODEX_HOME}\" && mv \"${LIVE_BACKUP_DIR}\" \"${CODEX_HOME}\""
