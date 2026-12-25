#!/bin/sh
set -e

if [ -n "${GITHUB_WORKSPACE}" ] ; then
  cd "${GITHUB_WORKSPACE}" || exit 1
fi

export REVIEWDOG_GITHUB_API_TOKEN="${INPUT_GITHUB_TOKEN}"

# setup vim-vimhelplint
VIMHELPLINT_PATH="$(mktemp -d)"
RESULT_LOG="$(mktemp)"
trap 'rm -rf "${VIMHELPLINT_PATH}" "${RESULT_LOG}"' EXIT HUP INT TERM
git clone --depth 1 https://github.com/machakann/vim-vimhelplint "${VIMHELPLINT_PATH}"

find "${INPUT_BASEDIR}" \( -name "*.txt" -or -name "*.??x" \) -type f -print0 \
  | xargs -0 -I {} vim -Nu NONE -N -i NONE -n -es \
    --cmd "set rtp+=${VIMHELPLINT_PATH}" \
      -c "filetype plugin on" \
      -c "edit {}" \
      -c "setlocal filetype=help" \
      -c "runtime ftplugin/help_lint.vim" \
      -c "redir! >> ${RESULT_LOG}" \
      -c "VimhelpLintEcho" \
      -c "redir END" \
      -c "qa!"

# display result
echo lint result
cat "${RESULT_LOG}"

# shellcheck disable=SC2086
cat "${RESULT_LOG}" | reviewdog                       \
      -efm="%f:%l:%c:%trror:%n:%m"                    \
      -efm="%f:%l:%c:%tarning:%n:%m"                  \
      -name="${INPUT_TOOL_NAME}"                      \
      -reporter="${INPUT_REPORTER:-github-pr-review}" \
      -filter-mode="${INPUT_FILTER_MODE}"             \
      -fail-on-error="${INPUT_FAIL_ON_ERROR}"         \
      -level="${INPUT_LEVEL}"                         \
      ${INPUT_REVIEWDOG_FLAGS}
