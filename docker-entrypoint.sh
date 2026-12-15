#!/bin/sh
set -u

mode=${FRP_MODE:-frpc}
if [ "$#" -gt 0 ]; then
  case "$1" in
    frpc|frps)
      mode=$1
      shift
      ;;
  esac
fi

case "$mode" in
  frpc|frps) ;;
  *)
    echo "Invalid FRP_MODE '$mode'; expected 'frpc' or 'frps'" >&2
    exit 2
    ;;
esac

config=${FRP_CONFIG:-/etc/frp/${mode}.toml}
if [ ! -r "$config" ]; then
  echo "FRP config is not readable: $config" >&2
  exit 2
fi

restart_delay=${FRP_RESTART_DELAY:-10}
case "$restart_delay" in
  ''|*[!0-9]*)
    echo "Invalid FRP_RESTART_DELAY '$restart_delay'; expected a non-negative integer" >&2
    exit 2
    ;;
esac

bin_dir=${FRP_BIN_DIR:-/usr/local/bin}
program=${bin_dir}/${mode}
if [ ! -x "$program" ]; then
  echo "FRP executable not found or not executable: $program" >&2
  exit 127
fi

stop_requested=0
child_pid=
delay_pid=

stop_children() {
  stop_requested=1
  if [ -n "$child_pid" ]; then
    kill -TERM "$child_pid" 2>/dev/null || :
  fi
  if [ -n "$delay_pid" ]; then
    kill -TERM "$delay_pid" 2>/dev/null || :
  fi
}

trap stop_children TERM INT

while [ "$stop_requested" -eq 0 ]; do
  "$program" -c "$config" "$@" &
  child_pid=$!
  printf 'Started %s with PID %s\n' "$mode" "$child_pid"

  wait "$child_pid"
  exit_status=$?
  child_pid=

  if [ "$stop_requested" -ne 0 ]; then
    break
  fi

  printf '%s exited with status %s; restarting in %s seconds\n' \
    "$mode" "$exit_status" "$restart_delay" >&2

  sleep "$restart_delay" &
  delay_pid=$!
  wait "$delay_pid" || :
  delay_pid=
done

exit 0
