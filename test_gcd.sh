#!/bin/bash
#
# test_gcd.sh : gcd.sh の動作確認テスト
#
#   gcd.sh にさまざまな入力を与え、想定どおりの挙動かを確認する。
#   1件でも想定と異なれば、失敗件数を表示して終了ステータス1で終了する。
#   (GitHub Actions はこの「エラー終了(0以外)」を検知してテスト失敗を通知する)
#   すべて想定どおりなら終了ステータス0で終了する。
#
set -u

# テスト対象(同じディレクトリにある gcd.sh)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
GCD="$SCRIPT_DIR/gcd.sh"

fail=0   # 失敗件数

# --- 正常系チェック: 出力が期待値と一致し、かつ終了ステータス0であること ---
check_ok() {
    local expected="$1"; shift
    local out status
    out=$(bash "$GCD" "$@" 2>/dev/null)
    status=$?
    if [ "$status" -eq 0 ] && [ "$out" = "$expected" ]; then
        echo "OK : gcd $* => $out"
    else
        echo "NG : gcd $* => 出力'$out'/終了$status  (期待: 出力'$expected'/終了0)"
        fail=$((fail + 1))
    fi
}

# --- 異常系チェック: エラー終了(終了ステータスが0以外)すること ---
check_error() {
    local desc="$1"; shift
    local out status
    out=$(bash "$GCD" "$@" 2>/dev/null)
    status=$?
    if [ "$status" -ne 0 ]; then
        echo "OK : ${desc} -> エラー終了 (status=$status)"
    else
        echo "NG : ${desc} -> エラー終了しなかった (status=$status, 出力'$out')"
        fail=$((fail + 1))
    fi
}

echo "===== gcd.sh テスト開始 ====="

echo "--- 正常系 ---"
check_ok 2          2 4            # 例: 2と4 -> 2
check_ok 6          12 18          # 一般的なケース
check_ok 1          7 13           # 互いに素 -> 1
check_ok 5          5 5            # 同じ数 -> その数
check_ok 1          1 100          # 1 を含む
check_ok 500000000  1000000000 500000000   # 大きい数

echo "--- 異常系(エラー終了すべき) ---"
check_error "引数が1個(少ない)"   3
check_error "引数が0個"
check_error "引数が3個(多い)"     4 8 12
check_error "文字を含む"          abc 4
check_error "両方とも文字"        foo bar
check_error "負の数"              -4 8
check_error "小数"                3.5 5
check_error "0 を含む"            0 5

echo "===== 結果 ====="
if [ "$fail" -eq 0 ]; then
    echo "すべてのテストに合格しました (PASS)"
    exit 0
else
    echo "失敗: ${fail} 件 (FAIL)"
    exit 1
fi
