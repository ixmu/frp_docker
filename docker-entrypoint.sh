#!/bin/sh
set -eu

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

exec "/usr/local/bin/$mode" -c "$config" "$@"
