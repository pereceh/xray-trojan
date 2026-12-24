#!/bin/sh
PORT="${PORT:-8080}"
UUID="${VLESS_UUID:-00000000-0000-0000-0000-000000000000}"
WS_PATH="${WS_PATH:-/vless}"
cat > /tmp/config.json <<JSON
{
  "log": {"loglevel": "warning"},
  "inbounds": [{
    "listen": "127.0.0.1",
    "port": 18081,
    "protocol": "vless",
    "settings": {"clients": [{"id": "${UUID}"}], "decryption": "none"},
    "streamSettings": {"network": "ws", "wsSettings": {"path": "${WS_PATH}"}}
  }],
  "outbounds": [{"protocol": "freedom"}]
}
JSON
xray run -c /tmp/config.json &
mkdir -p /tmp/nginx
cat > /tmp/nginx.conf <<NGINX
worker_processes 1;
pid /tmp/nginx.pid;
error_log /dev/stderr;
events { worker_connections 1024; }
http {
  access_log off;
  client_body_temp_path /tmp/nginx/body;
  proxy_temp_path /tmp/nginx/proxy;
  fastcgi_temp_path /tmp/nginx/fastcgi;
  uwsgi_temp_path /tmp/nginx/uwsgi;
  scgi_temp_path /tmp/nginx/scgi;
  server {
    listen ${PORT};
    location = ${WS_PATH} {
      proxy_pass http://127.0.0.1:18081;
      proxy_http_version 1.1;
      proxy_set_header Upgrade \$http_upgrade;
      proxy_set_header Connection "upgrade";
      proxy_set_header Host \$host;
    }
    location / { return 200 "ok\n"; }
  }
}
NGINX
exec nginx -c /tmp/nginx.conf -g 'daemon off;'
