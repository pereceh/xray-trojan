#!/bin/sh
PORT="${PORT:-8080}"
PASSWORD="${TROJAN_PASSWORD:-changeme}"
WS_PATH="${WS_PATH:-/trojan}"
mkdir -p /tmp/www
echo ok > /tmp/www/index.html
echo ok > /tmp/www/health
busybox httpd -p 18080 -h /tmp/www
cat > /tmp/config.json <<JSON
{
  "log": {"loglevel": "warning"},
  "inbounds": [{
    "port": ${PORT},
    "protocol": "trojan",
    "settings": {
      "clients": [{"password": "${PASSWORD}"}],
      "fallbacks": [{"dest": 18080}]
    },
    "streamSettings": {"network": "ws", "wsSettings": {"path": "${WS_PATH}"}}
  }],
  "outbounds": [{"protocol": "freedom"}]
}
JSON
exec xray run -c /tmp/config.json
