FROM debian:bookworm

# Instala NGINX y OpenSSL (para generar el certificado TLS autofirmado)
RUN apt-get update && \
	apt-get install -y --no-install-recommends \
		nginx \
		openssl && \
	rm -rf /var/lib/apt/lists/*

# Crea el directorio donde se guardarán el certificado y la clave privada
RUN mkdir -p /etc/nginx/ssl

# Copia nuestra configuración personalizada de NGINX
COPY conf/nginx.conf /etc/nginx/conf.d/default.conf

# Copia el script de arranque y le da permisos de ejecución
COPY tools/init_nginx.sh /usr/local/bin/init_nginx.sh
RUN chmod +x /usr/local/bin/init_nginx.sh

EXPOSE 443

ENTRYPOINT ["/usr/local/bin/init_nginx.sh"]
