#!/bin/sh
set -e

cd /workdir


echo "Usage:"
echo " cargo init                 # Create new your urst package"
echo " cargo build|b              # Build Your rust packaghe in debug mode"
echo " cargo build|b --release|-r # Build Your rust packaghe in release mode"
echo " cargo check|c              # Check Your rust packaghe"
echo " cargo run                  # Run your rust package"
echo " cargo run -q               # Run your rust package with secret"
echo " cargo fmt                  # Fortmat your rust code"

TUTORIAL_ENV_FILE="${TUTORIAL_ENV_FILE:-/workdir/.env.tutorial}"
if [ -f "${TUTORIAL_ENV_FILE}" ]; then
    # Load saved tutorial state (TUTORIAL_MODE / TUTORIAL_STEP)
    . "${TUTORIAL_ENV_FILE}"
fi

export TUTORIAL_ENV_FILE
export TUTORIAL_MODE="${TUTORIAL_MODE:-1}"
export TUTORIAL_STEP="${TUTORIAL_STEP:-01}"
export TUTORIAL_PROGRESS="${TUTORIAL_PROGRESS:-0}"

if [ $# -gt 0 ]; then
    exec "$@"
else
    cat > /tmp/gh-linux-tutorial.bashrc <<'EOF'
[ -f /etc/bash.bashrc ] && . /etc/bash.bashrc
[ -f "$HOME/.bashrc" ] && . "$HOME/.bashrc"

__gh_linux_tutorial_prompt() {
    if [ "${TUTORIAL_MODE:-1}" = "1" ]; then
        local _result_mark
        case "${TUTORIAL_RESULT:-}" in
            ok)   _result_mark=" \[\033[32m\]✅\[\033[0m\]" ;;
            fail) _result_mark=" \[\033[31m\]❌\[\033[0m\]" ;;
            *)    _result_mark="" ;;
        esac
        PS1="\[\033[1;30;46m\] 🧭 ${TUTORIAL_PROGRESS:-0}% STEP:${TUTORIAL_STEP:-00} \[\033[0m\]${_result_mark} \w\$ "
    fi

    printf 'TUTORIAL_MODE=%s\nTUTORIAL_STEP=%s\nTUTORIAL_RESULT=%s\nTUTORIAL_PROGRESS=%s\n' "${TUTORIAL_MODE:-1}" "${TUTORIAL_STEP:-01}" "${TUTORIAL_RESULT:-}" "${TUTORIAL_PROGRESS:-0}" > "${TUTORIAL_ENV_FILE}"
}

if [ -n "${PROMPT_COMMAND:-}" ]; then
    PROMPT_COMMAND="__gh_linux_tutorial_prompt; ${PROMPT_COMMAND}"
else
    PROMPT_COMMAND="__gh_linux_tutorial_prompt"
fi
EOF

    exec bash --rcfile /tmp/gh-linux-tutorial.bashrc -i
fi
