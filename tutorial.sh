#!/usr/bin/env bash
set -euo pipefail

STATE_FILE="${TUTORIAL_ENV_FILE:-/workdir/.env.tutorial}"

_tutorial_exit() {
  echo
  echo "チュートリアルを終了します。進捗は保存されています。"
  save_state
  exit 0
}

trap '_tutorial_exit' INT TERM

QUESTION_FILES=(
  "/workdir/docs/1-ls/1.ls-questin.txt"
  "/workdir/docs/1-ls/2.ls-la-questin.txt"
)

ANSWER_FILES=(
  "/workdir/docs/1-ls/1.ls-answer.txt"
  "/workdir/docs/1-ls/2.ls-la-answer.txt"
)

EXPECTED_COMMANDS=(
  "ls"
  "ls -la"
)

normalize_input() {
  local s="$1"
  # Trim leading/trailing whitespace and collapse internal spaces.
  s="$(printf '%s' "$s" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//; s/[[:space:]]+/ /g')"
  printf '%s' "$s"
}

is_correct_answer() {
  local idx="$1"
  local input
  input="$(normalize_input "$2")"

  if (( idx == 0 )); then
    [[ "$input" == "ls" ]]
    return
  fi

  if (( idx == 1 )); then
    local has_a=0 has_l=0
    local token opts i
    read -r -a parts <<< "$input"

    [[ "${parts[0]:-}" == "ls" ]] || return 1

    for (( i=1; i<${#parts[@]}; i++ )); do
      token="${parts[$i]}"
      if [[ "$token" == "--color=auto" ]]; then
        continue
      fi

      if [[ "$token" == -* ]]; then
        opts="${token#-}"
        [[ -n "$opts" ]] || return 1
        [[ "$opts" == *a* ]] && has_a=1
        [[ "$opts" == *l* ]] && has_l=1
        continue
      fi

      return 1
    done

    [[ $has_a -eq 1 && $has_l -eq 1 ]]
    return
  fi

  return 1
}

load_state() {
  if [[ -f "$STATE_FILE" ]]; then
    # shellcheck disable=SC1090
    source "$STATE_FILE"
  fi

  TUTORIAL_MODE="${TUTORIAL_MODE:-1}"
  TUTORIAL_STEP="${TUTORIAL_STEP:-01}"
  TUTORIAL_PROGRESS="${TUTORIAL_PROGRESS:-0}"
}

save_state() {
  printf 'TUTORIAL_MODE=%s\nTUTORIAL_STEP=%s\nTUTORIAL_RESULT=%s\nTUTORIAL_PROGRESS=%s\n' "$TUTORIAL_MODE" "$TUTORIAL_STEP" "${TUTORIAL_RESULT:-}" "${TUTORIAL_PROGRESS:-0}" > "$STATE_FILE"
}

normalize_step() {
  local raw
  raw="${TUTORIAL_STEP:-01}"
  raw="${raw#0}"
  [[ -z "$raw" ]] && raw=0
  if ! [[ "$raw" =~ ^[0-9]+$ ]]; then
    raw=1
  fi

  if (( raw < 1 )); then
    raw=1
  fi

  if (( raw > ${#QUESTION_FILES[@]} )); then
    raw=1
  fi

  TUTORIAL_STEP=$(printf '%02d' "$raw")
}

show_question() {
  local idx="$1"
  local total step_num
  local file="${QUESTION_FILES[$idx]}"

  if [[ ! -f "$file" ]]; then
    echo "Lesson file not found: $file"
    exit 1
  fi

  total=${#QUESTION_FILES[@]}
  step_num=$((idx + 1))
  TUTORIAL_PROGRESS=$((step_num * 100 / total))

  echo
  echo "========== Lesson ${TUTORIAL_STEP} (${TUTORIAL_PROGRESS}%) / Question =========="
  cat "$file"
  echo "============================================="
}

show_answer() {
  local idx="$1"
  local file="${ANSWER_FILES[$idx]}"

  if [[ ! -f "$file" ]]; then
    echo "Answer file not found: $file"
    exit 1
  fi

  echo
  echo "---------- Answer ----------"
  cat "$file"
  echo "----------------------------"
}

main() {
  load_state
  normalize_step
  TUTORIAL_MODE=1

  while true; do
    local step_num idx expected input
    step_num=$((10#$TUTORIAL_STEP))
    idx=$((step_num - 1))

    show_question "$idx"
    expected="${EXPECTED_COMMANDS[$idx]}"

    echo
    echo "上の解説を読んで、正解コマンドを入力してください。"
    echo "( 終了: exit または q  /  リセット: reset )"
    read -r -p "answer> " input || _tutorial_exit

    if [[ "$input" == "exit" || "$input" == "q" ]]; then
      _tutorial_exit
    fi

    if [[ "$input" == "reset" ]]; then
      TUTORIAL_STEP="01"
      TUTORIAL_RESULT=""
      TUTORIAL_PROGRESS=0
      save_state
      echo "リセットしました。STEP 01 から再開します。"
      continue
    fi

    if is_correct_answer "$idx" "$input"; then
      TUTORIAL_RESULT=ok
      echo "正解です。コマンドを実行します: $input"
      eval "$input"
      show_answer "$idx"

      step_num=$((step_num + 1))
      if (( step_num > ${#QUESTION_FILES[@]} )); then
        echo
        echo "全てのレッスンを完了しました。"
        TUTORIAL_MODE=0
        TUTORIAL_STEP=$(printf '%02d' "${#QUESTION_FILES[@]}")
        TUTORIAL_PROGRESS=100
        save_state
        exit 0
      fi

      TUTORIAL_STEP=$(printf '%02d' "$step_num")
      save_state
      echo
      echo "次のレッスンへ進みます。現在 STEP=${TUTORIAL_STEP}"
    else
      TUTORIAL_RESULT=fail
      save_state
      echo "不正解です。もう一度試してください。"
      echo "ヒント: 空白やオプションを含めて一致させてください。"
    fi
  done
}

main "$@"
