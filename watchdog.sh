#!/data/data/com.termux/files/usr/bin/bash
#
# DragonAssistant Termux Watchdog
# 监控无障碍服务与 Termux 回环 HTTP 服务；异常时发通知并引导用户打开应用。
#
# 重要：Termux 以普通应用 UID 运行，无法直接启动别的应用的未导出 Service，
# 也不能替用户开启无障碍服务。因此本脚本只做「检测 + 通知 + 打开系统页面」，
# 不执行 am startservice 之类的无效恢复动作。
#
# 用法：
#   1. 复制为 ~/.termux/boot/watchdog.sh
#   2. chmod +x ~/.termux/boot/watchdog.sh
#   3. 可选：export DRAGON_PKG=com.dragonassistant.play（默认自动检测）
#
# 依赖：termux-api（termux-notification）、curl
#      pkg install termux-api curl

set -uo pipefail

CHECK_INTERVAL="${CHECK_INTERVAL:-30}"
MAX_FAIL="${MAX_FAIL:-3}"
A11Y_MARKER="DragonAccessibilityService"
TERMUX_HTTP_URL="${TERMUX_HTTP_URL:-http://127.0.0.1:8765/health}"
NOTIFICATION_ID="${NOTIFICATION_ID:-8765}"

log() { printf '[%s] %s\n' "$(date '+%H:%M:%S')" "$*"; }

detect_package() {
    if [ -n "${DRAGON_PKG:-}" ]; then
        printf '%s\n' "$DRAGON_PKG"
        return 0
    fi

    local pkg
    for pkg in com.dragonassistant.play com.dragonassistant.thirdparty com.dragonassistant; do
        if pm list packages 2>/dev/null | grep -qx "package:${pkg}"; then
            printf '%s\n' "$pkg"
            return 0
        fi
    done
    printf '%s\n' "com.dragonassistant.thirdparty"
}

DRAGON_PKG="$(detect_package)"
log "监控包名: ${DRAGON_PKG}"

notify() {
    local content="$1"
    local action_label="${2:-}"
    local action_cmd="${3:-}"

    command -v termux-notification >/dev/null 2>&1 || return 0

    if [ -n "$action_label" ] && [ -n "$action_cmd" ]; then
        termux-notification \
            --id "$NOTIFICATION_ID" \
            --title "白龙助手守护" \
            --content "$content" \
            --priority high \
            --action "${action_label},${action_cmd}" \
            >/dev/null 2>&1 || true
    else
        termux-notification \
            --id "$NOTIFICATION_ID" \
            --title "白龙助手守护" \
            --content "$content" \
            --priority high \
            >/dev/null 2>&1 || true
    fi
}

# 0=正常，1=未开启，2=无法读取（不计数，避免误报）
check_accessibility() {
    local enabled
    enabled="$(settings get secure enabled_accessibility_services 2>/dev/null)" || return 2
    [ -n "$enabled" ] || return 1
    printf '%s' "$enabled" | grep -q "$A11Y_MARKER" && return 0
    return 1
}

check_termux_http() {
    curl -sf --max-time 3 "$TERMUX_HTTP_URL" >/dev/null 2>&1
}

main() {
    log "DragonAssistant Watchdog 启动 (PID: $$)"
    notify "守护已启动，正在监控无障碍服务与 Termux HTTP。"

    local a11y_fail=0
    local http_fail=0
    local a11y_notified=0
    local http_notified=0

    while true; do
        check_accessibility
        case $? in
            0)
                if [ "$a11y_fail" -ge "$MAX_FAIL" ]; then
                    notify "无障碍服务已恢复。"
                    log "无障碍服务已恢复"
                fi
                a11y_fail=0
                a11y_notified=0
                ;;
            1)
                a11y_fail=$((a11y_fail + 1))
                log "无障碍服务未开启 (${a11y_fail}/${MAX_FAIL})"
                if [ "$a11y_fail" -ge "$MAX_FAIL" ] && [ "$a11y_notified" -eq 0 ]; then
                    notify "无障碍服务未开启，点此打开系统设置。" \
                        "打开设置" "am start -a android.settings.ACCESSIBILITY_SETTINGS"
                    a11y_notified=1
                fi
                ;;
            *)
                a11y_fail=0
                ;;
        esac

        if check_termux_http; then
            if [ "$http_fail" -ge "$MAX_FAIL" ]; then
                notify "Termux HTTP 服务已恢复。"
                log "Termux HTTP 服务已恢复"
            fi
            http_fail=0
            http_notified=0
        else
            http_fail=$((http_fail + 1))
            log "Termux HTTP 无响应 (${http_fail}/${MAX_FAIL})"
            if [ "$http_fail" -ge "$MAX_FAIL" ] && [ "$http_notified" -eq 0 ]; then
                notify "Termux HTTP 服务无响应，点此打开白龙助手。" \
                    "打开应用" "am start -n ${DRAGON_PKG}/.presentation.SplashActivity"
                http_notified=1
            fi
        fi

        sleep "$CHECK_INTERVAL"
    done
}

trap 'log "Watchdog 收到停止信号"; exit 0' INT TERM

main
