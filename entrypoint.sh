#!/bin/sh
PORT="${PORT:-8080}"
UUID="${VLESS_UUID:-00000000-0000-0000-0000-000000000000}"
WS_PATH="${WS_PATH:-/vless}"
cat > /tmp/config.json <<JSON
{
  "log": {"loglevel": "warning"},
  "inbounds": [
    {
      "port": ${PORT},
      "protocol": "vless",
      "settings": {
        "clients": [{"id": "${UUID}"}],
        "decryption": "none",
        "fallbacks": [{"dest": 18080}]
      },
      "streamSettings": {"network": "ws", "wsSettings": {"path": "${WS_PATH}"}}
    },
    {
      "listen": "127.0.0.1",
      "port": 18080,
      "protocol": "dokodemo-door",
      "settings": {"address": "1.1.1.1", "port": 80, "network": "tcp"}
    }
  ],
  "outbounds": [{"protocol": "freedom"}]
}
JSON
exec xray run -c /tmp/config.json
