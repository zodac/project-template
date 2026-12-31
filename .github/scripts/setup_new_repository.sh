#!/bin/bash
# ------------------------------------------------------------------------------
# Script Name:  setup_new_repository.sh
#
# Description:  Finishes a repository that was just created from zodac/project-template, ONCE:
#                 - moves each submodule to its highest X.Y.Z tag
#                 - replaces the template's ai-sandbox files with a fresh `ai-sandbox/sandbox.sh init`
#                 - puts the repository's name in README.md and .claude/CLAUDE.md
#                 - removes the README's part about the template, this script and its workflow
#
#               Run by .github/workflows/setup_new_repository.yml on the first push. It only edits files: the
#               workflow commits them, and after a run by hand that is yours to do.
#
# Usage:        .github/scripts/setup_new_repository.sh [<repository name>]
#                 The name defaults to the GitHub repository's: the workflow's, else the origin remote's.
#
# Requirements: bash, git, jq, GNU grep/sed/sort
# ------------------------------------------------------------------------------
set -euo pipefail
shopt -s inherit_errexit

TEMPLATE_NAME="project-template"

cd "$(dirname "${BASH_SOURCE[0]}")/../.."

name="${1:-${GITHUB_REPOSITORY:-}}"
[[ -n "${name}" ]] || name="$(git remote get-url origin)"
name="${name##*[/:]}"
name="${name%.git}"

if [[ ! "${name}" =~ ^[A-Za-z0-9._-]+$ ]]; then
    echo "❌ '${name}' is not a repository name" >&2
    exit 1
fi
if [[ "${name}" == "${TEMPLATE_NAME}" ]]; then
    echo "❌ This is the template itself, not a repository created from it" >&2
    exit 1
fi
# The template's files are deleted and made again below, which must not take anyone's own edits with it
changes="$(git status --porcelain)"
if [[ -n "${changes}" ]]; then
    echo "❌ There are uncommitted changes: commit or discard them first" >&2
    exit 1
fi

echo "🔍 Submodules"
submodules="$(git config -f .gitmodules --get-regexp '\.path$' | cut -d' ' -f2)"
while IFS= read -r path; do
    # Added again if GitHub's copy of the template lost the commit it was pinned to
    if git ls-files --error-unmatch "${path}" >/dev/null 2>&1; then
        git submodule --quiet update --init "${path}"
    else
        url="$(git config -f .gitmodules --get "submodule.${path}.url")"
        git submodule --quiet add --force "${url}" "${path}"
    fi
    git -C "${path}" fetch --quiet --tags origin
    newest="$(git -C "${path}" tag | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1)"
    git -C "${path}" -c advice.detachedHead=false checkout --quiet "refs/tags/${newest}"
    echo "  ${path}: ${newest}"
done <<< "${submodules}"

echo "🔍 ai-sandbox"
# Only the committed files: a sandbox that already ran here keeps its history (.claude-history)
git ls-files -z -- ai-sandbox-configuration .run .claude/settings.json | xargs -0 rm -f --
ai-sandbox/sandbox.sh init

echo "🔍 ${name}"
sed -i "1s/^# ${TEMPLATE_NAME}\$/# ${name}/" README.md .claude/CLAUDE.md
sed -i '/^<!-- BEGIN TEMPLATE/,/^<!-- END TEMPLATE/d' README.md
# The blank lines on both sides of the removed part are now next to each other
sed -i '/^$/N;/^\n$/D' README.md

# The new project's licence starts this year, not in the template's
year="$(date +%Y)"
sed -i -E "s/^(Copyright \(c\)) [0-9-]+ /\1 ${year} /" LICENSE

rm -f .github/workflows/setup_new_repository.yml .github/scripts/setup_new_repository.sh
echo "✅ ${name} is set up: review and commit the changes"
