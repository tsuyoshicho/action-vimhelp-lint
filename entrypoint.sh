#!/bin/sh
set -e

if [ -n "${GITHUB_WORKSPACE}" ] ; then
  cd "${GITHUB_WORKSPACE}" || exit 1
fi

export REVIEWDOG_GITHUB_API_TOKEN="${INPUT_GITHUB_TOKEN}"

# setup vim-vimhelplint
VIMHELPLINT_PATH="$(mktemp -d)"
RESULT_LOG="$(mktemp)"
FILES_LOG="$(mktemp)"
trap 'rm -rf "${VIMHELPLINT_PATH}" "${RESULT_LOG}" "${FILES_LOG}"' EXIT
trap 'exit 1' HUP INT TERM

if [ ! -d "${INPUT_BASEDIR}" ]; then
  echo "vimhelplint: basedir does not exist: ${INPUT_BASEDIR}" >&2
  exit 1
fi

find "${INPUT_BASEDIR}" \( -name "*.txt" -or -name "*.??x" \) -type f -print0 > "${FILES_LOG}"
if [ ! -s "${FILES_LOG}" ]; then
  echo "vimhelplint: no help files found under ${INPUT_BASEDIR}"
  if [ -n "${GITHUB_OUTPUT}" ]; then
    echo "lint_diagnostics=0" >> "${GITHUB_OUTPUT}"
  fi
  exit 0
fi

git clone --depth 1 https://github.com/machakann/vim-vimhelplint "${VIMHELPLINT_PATH}"

if xargs -0 -I {} vim -Nu NONE -N -i NONE -n -es \
    --cmd "set rtp+=${VIMHELPLINT_PATH}" \
      -c "filetype plugin on" \
      -c "edit {}" \
      -c "setlocal filetype=help" \
      -c "runtime ftplugin/help_lint.vim" \
      -c "redir! >> ${RESULT_LOG}" \
      -c "VimhelpLintEcho" \
      -c "redir END" \
      -c "qa!" < "${FILES_LOG}"; then
  :
else
  echo "vimhelplint: Vim failed while checking help files" >&2
  cat "${RESULT_LOG}" >&2
  exit 1
fi

# display result
echo lint result
cat "${RESULT_LOG}"

DIAGNOSTIC_COUNT="$(awk '/:[0-9]+:[0-9]+:(Error|Warning):[0-9]+:/ { count++ } END { print count+0 }' "${RESULT_LOG}")"
if [ -n "${GITHUB_OUTPUT}" ]; then
  echo "lint_diagnostics=${DIAGNOSTIC_COUNT}" >> "${GITHUB_OUTPUT}"
fi

# shellcheck disable=SC2086
reviewdog < "${RESULT_LOG}"                         \
      -efm="%f:%l:%c:%trror:%n:%m"                    \
      -efm="%f:%l:%c:%tarning:%n:%m"                  \
      -name="${INPUT_TOOL_NAME}"                      \
      -reporter="${INPUT_REPORTER:-github-pr-review}" \
      -filter-mode="${INPUT_FILTER_MODE}"             \
      -fail-on-error="${INPUT_FAIL_ON_ERROR}"         \
      -level="${INPUT_LEVEL}"                         \
      ${INPUT_REVIEWDOG_FLAGS}
