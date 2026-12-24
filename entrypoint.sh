#!/bin/sh
PORT="${PORT:-8080}"
PASSWORD="${TROJAN_PASSWORD:-changeme}"
WS_PATH="${WS_PATH:-/trojan}"
cat > /tmp/config.json <<JSON
{
  "log": {"loglevel": "warning"},
  "inbounds": [{
    "port": ${PORT},
    "protocol": "trojan",
    "settings": {"clients": [{"password": "${PASSWORD}"}]},
    "streamSettings": {"network": "ws", "wsSettings": {"path": "${WS_PATH}"}}
  }],
  "outbounds": [{"protocol": "freedom"}]
}
JSON
exec xray run -c /tmp/config.json
