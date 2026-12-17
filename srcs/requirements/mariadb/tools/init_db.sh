#!/bin/bash

# ==============================================================================
# SCRIPT DE ARRANQUE E INICIALIZACION DE MARIADB (init_db.sh)
# ==============================================================================

# Detiene el script inmediatamente si cualquier comando devuelve un error
set -e

MYSQL_ROOT_PASSWORD="$(cat /run/secrets/db_root_password)"
MYSQL_PASSWORD="$(cat /run/secrets/db_password)"

# ------------------------------------------------------------------------------
# 1. COMPROBAR SI LA BASE DE DATOS YA ESTA INICIALIZADA EN EL VOLUMEN
# ------------------------------------------------------------------------------
# Al usar un volumen persistente (/var/lib/mysql --> /home/unovo-ru/data/mariadb),
# la primera vez que levantamos el proyecto la carpeta estara vacia (o sin nuestra
# base de datos "wordpress"). En reinicios posteriores con "make down" y "make up"
# la carpeta ya existira y este bloque se saltara para no borrar ni sobreescribir
# los datos existentes
if [ ! -d "/var/lib/mysql/${MYSQL_DATABASE}" ]; then

	echo "[MariaDB] Primera ejecucion: inicializando estructura de datos..."
	# Crea las tablas internas del sistema de MariaDB si el volumen esta vacio
	mysql_install_db --user=mysql --datadir=/var/lib/mysql > /dev/null

	# Arranca el servidor MariaDB temporalmente en segundo plano solo para poder
	# ejecutar las consultas SQL de configuracion inicial (--skip-networking
	# evita que nadie externo se conecte mientras aun no tiene contrasena).
	mysqld --user=mysql --skip-networking &
	pid="$!"

	# Espera activa hasta que el proceso temporal responda al ping interno
	until mysqladmin ping --silent; do
		sleep 1
	done

	echo "[MariaDB] Configurando usuario root, base de datos y usuario de WordPress..."

	# Ejecuta el bloque SQL leyendo las variables de entorno inyectadas desde srcs/.env:
	# - FLUSH PRIVILEGES: recarga la tabla de permisos en memoria.
	# - ALTER USER 'root'@'localhost': asigna la contrasena de administrador.
	# - CREATE DATABASE IF NOT EXISTS: crea la base de datos "wordpress".
	# - CREATE USER ... @'%': crea el usuario "wp_user" permitiendo conexiones
	#   desde cualquier host de la red interna Docker ('%'), no solo localhost.
	# - GRANT ALL PRIVILEGES: le da control total unicamente sobre esa base de datos.
	mysql -u root << EOF

FLUSH PRIVILEGES;
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
FLUSH PRIVILEGES;
EOF

	# Apaga de forma limpia la instancia temporal usando la nueva contrasena de root
	mysqladmin -u root -p"${MYSQL_ROOT_PASSWORD}" shutdown
	wait "$pid"

	echo "[MariaDB] Inicializacion completada con exito."
else
	echo "[MariaDB] Base de datos '${MYSQL_DATABASE}' ya existente. Saltando inicializacion."
fi

# ------------------------------------------------------------------------------
# 2. ARRANQUE DEFINITIVO EN PRIMER PLANO (PID 1)
# ------------------------------------------------------------------------------
# "exec" reemplaza el proceso actual de Bash por el servidor "mariadbd".
# Esto es obligatorio en Docker: si mariadbd corriera en segundo plano, el
# script terminaria y Docker cerraria el contenedor inmediatamente. Al usar
# exec, mariadbd hereda el PID 1 y mantiene el contenedor vivo.
echo "[MariaDB] Arrancando servidor MariaDB en primer plano..."
exec mariadbd --user=mysql --console