#!/usr/bin/env bash
# run_in_background の Bash 呼び出しで nohup / setsid / disown / ジョブ制御の & を弾く。
#
# run_in_background はハーネスがプロセスを追跡し、終了時に通知を返す。そこへ & を足すと
# 追跡対象が即座に終了するので通知が意味を失い、自前の待機ループを書く動機が生まれる。
# その待機ループが壊れる（pgrep が自分自身にマッチする等）のが実際の事故の形。
#
# 判定は run_in_background が true のときだけ。前面実行の & には触らない。
set -uo pipefail

input=$(cat)
cmd=$(jq -r '.tool_input.command // ""' <<<"$input" 2>/dev/null)

# パターン照合で他プロセスを殺さない。`pkill -f <文字列>` はハーネスが走らせている
# バックグラウンドタスクのシェル自身にもマッチし、追跡中のタスクを巻き添えで殺す
# (2026-08-27 に 4 タスクが exit 144 で落ちた)。止めたいものは PID か TaskStop で指す。
# コマンド位置にあるものだけを見る。引用符やヒアドキュメントの中で語として現れる
# だけなら実行されないので通す (テストや文書が書けなくなる)。
if grep -qE '(^|[;&|][[:space:]]*)[[:space:]]*(pkill|killall)[[:space:]]' <<<"$cmd"; then
  jq -n '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: (
        "pkill / killall はパターンが自分自身とハーネスのタスクにマッチする。\n" +
        "ハーネスが追跡しているジョブは TaskStop で止める。\n" +
        "それ以外は pgrep で PID を確かめてから kill <PID> で指す。"
      )
    }
  }'
  exit 0
fi

bg=$(jq -r '.tool_input.run_in_background // false' <<<"$input" 2>/dev/null)
[[ "$bg" != "true" ]] && exit 0

# ジョブ制御の & のみを拾う。&& と 2>&1 は前後の文字で除外する。
if grep -qE '(^|[^&>])&([^&]|$)' <<<"$cmd"; then
  hit="ジョブ制御の &"
elif grep -qwE 'nohup|setsid|disown' <<<"$cmd"; then
  hit="nohup / setsid / disown"
else
  exit 0
fi

jq -n --arg hit "$hit" '{
  hookSpecificOutput: {
    hookEventName: "PreToolUse",
    permissionDecision: "deny",
    permissionDecisionReason: (
      "run_in_background に " + $hit + " を併用している。外して同じコマンドを渡す。\n" +
      "run_in_background はプロセスを追跡して終了時に通知を返すので & は要らない。\n" +
      "付けると追跡対象が即座に終了し、通知が本体の完了を意味しなくなる。\n" +
      "条件の待ち合わせが要るなら Monitor か、条件成立で exit する until ループを使う。"
    )
  }
}'
