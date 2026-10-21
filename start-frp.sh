#!/bin/sh

frp_pid=
sleep_pid=

stop_frp() {
  trap - TERM INT
  if [ -n "$sleep_pid" ]; then
    kill -TERM "$sleep_pid" 2>/dev/null || :
    wait "$sleep_pid" 2>/dev/null || :
  fi
  if [ -n "$frp_pid" ]; then
    kill -TERM "$frp_pid" 2>/dev/null || :
    wait "$frp_pid" 2>/dev/null || :
  fi
  exit 0
}

trap stop_frp TERM INT

sleep 10 &
sleep_pid=$!
wait "$sleep_pid"
sleep_pid=

while :; do
  "$@" &
  frp_pid=$!

  printf 'Started frp process with PID %s\n' "$frp_pid"

  while :; do
    if [ ! -r "/proc/$frp_pid/stat" ]; then
      break
    fi

    process_stat=$(cat "/proc/$frp_pid/stat") || break
    process_state=${process_stat##*) }
    process_state=${process_state%% *}
    if [ "$process_state" = Z ]; then
      break
    fi

    sleep 60 &
    sleep_pid=$!
    wait "$sleep_pid"
    sleep_pid=
  done

  wait "$frp_pid"
  exit_status=$?
  printf 'frp process exited with status %s; restarting\n' "$exit_status"
  frp_pid=
done
