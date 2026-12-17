FROM debian:bookworm

RUN apt-get update && \
	apt-get install -y --no-install-recommends \
		php-fpm \
		php-mysql \
        php-zip \
		curl \
		ca-certificates \
		mariadb-client && \
	rm -rf /var/lib/apt/lists/*

# Instala WP-CLI (herramienta oficial por línea de comandos para WordPress)
RUN curl -fsSL https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -o /usr/local/bin/wp && \
	chmod +x /usr/local/bin/wp

# Crea directorio del PID de PHP-FPM y la raíz web con permisos para www-data
RUN mkdir -p /run/php /var/www/html && \
	chown -R www-data:www-data /run/php /var/www/html

COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY tools/setup_wp.sh /usr/local/bin/setup_wp.sh
RUN chmod +x /usr/local/bin/setup_wp.sh

WORKDIR /var/www/html

EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/setup_wp.sh"]