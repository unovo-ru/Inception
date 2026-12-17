#!/bin/bash

set -e

# Genera el certificado TLS autofirmado si no existe todavía
if [ ! -f /etc/nginx/ssl/inception.crt ]; then
	echo "[NGINX] Generando certificado TLS autofirmado para ${DOMAIN_NAME}..."
	openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
		-keyout /etc/nginx/ssl/inception.key \
		-out /etc/nginx/ssl/inception.crt \
		-subj "/C=ES/ST=Malaga/L=Malaga/O=42/OU=42Malaga/CN=${DOMAIN_NAME}"
fi

# Arranca NGINX en primer plano (PID 1) para que el contenedor no se cierre
echo "[NGINX] Arrancando NGINX en primer plano..."
exec nginx -g "daemon off;"