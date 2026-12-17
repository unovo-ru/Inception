#!/bin/bash

set -e

MYSQL_PASSWORD="$(cat /run/secrets/db_password)"
WORDPRESS_ADMIN_PASSWORD="$(cat /run/secrets/wp_admin_password)"
WORDPRESS_USER_PASSWORD="$(cat /run/secrets/wp_user_password)"

cd /var/www/html

echo "[WordPress] Esperando conexion con MariaDB en ${WORDPRESS_DB_HOST}..."
until mysqladmin ping -h"mariadb" -u"${MYSQL_USER}" -p"${MYSQL_PASSWORD}" --silent; do
	sleep 2
done
echo "[WordPress] Conexion con MariaDB establecida."

if [ ! -f "/var/www/html/wp-config.php" ]; then

	echo "[WordPress] Descargando nucleo de WordPress..."
	wp core download --allow-root

	echo "[WordPress] Creando wp-config.php..."
	wp config create \
		--dbname="${MYSQL_DATABASE}" \
		--dbuser="${MYSQL_USER}" \
		--dbpass="${MYSQL_PASSWORD}" \
		--dbhost="${WORDPRESS_DB_HOST}" \
		--allow-root

	echo "[WordPress] Instalando WordPress y creando usuario administrador..."
	wp core install \
		--url="https://${DOMAIN_NAME}" \
		--title="${WORDPRESS_TITLE}" \
		--admin_user="${WORDPRESS_ADMIN_USER}" \
		--admin_password="${WORDPRESS_ADMIN_PASSWORD}" \
		--admin_email="${WORDPRESS_ADMIN_EMAIL}" \
		--skip-email \
		--allow-root

	echo "[WordPress] Creando segundo usuario obligatorio..."
	wp user create \
		"${WORDPRESS_USER}" \
		"${WORDPRESS_USER_EMAIL}" \
		--role=author \
		--user_pass="${WORDPRESS_USER_PASSWORD}" \
		--allow-root

	chown -R www-data:www-data /var/www/html
	echo "[WordPress] Instalacion completada."
else
	echo "[WordPress] wp-config.php ya existente. Saltando instalacion."
fi

echo "[WordPress] Arrancando PHP-FPM 8.2 en primer plano..."
exec php-fpm8.2 -F