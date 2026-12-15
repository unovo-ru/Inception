# ==============================================================================
# IMAGEN BASE (OBLIGATORIO POR SUBJECT: PENULTIMA ESTABLE DE DEBIAN O ALPINE)
# ==============================================================================
# Nunca usamos la etiqueta ":latest" (prohibido por el subject).
# Usamos "debian:bookworm" (estable anterior) para garantizar compatibilidad
# y estabilidad de paquetes sin descargar imagenes preconfiguradas de DockerHub.
FROM debian:bookworm

# ==============================================================================
# INSTALACION DE PAQUETES Y LIMPIEZA DE CACHE
# ==============================================================================
# - apt-get update: actualiza la lista de repositorios disponibles.
# - apt-get install -y mariadb-server: instala el motor de base de datos
#	y el cliente mysqladmin (necesario para el healthcheck del docker-compose.yml).
# - rm -rf /var/lib/apt/lists/*: borra la cache de apt para reducir el tamaño
#	final de la imagen Docker
RUN apt-get update && \
	apt-get install -y --no-install-recommends mariadb-server && \
	rm -rf /var/lib/apt/lists/*

# ==============================================================================
# PREPARACION DE DIRECTORIOS Y PERMISOS DE EJECUCION
# ==============================================================================
# Crea /run/mysql donde MariaDB guarda su socket Unix (mysql.sock) y su
# archivo PID al arrancar, asignando la propiedad al usuario "mysql".
# Sin este durectorio con permisos de "mysql", el daemon falla al inicar
RUN mkdir -p /run/mysqld && \
    chown -R mysql:mysql /run/mysqld && \
    chown -R mysql:mysql /var/lib/mysql

# ==============================================================================
# COPIA DE ARCHIVOS DE CONFIGURACION Y SCRIPT DE ARRANQUE
# ==============================================================================
# Copia la configuracion de red personalizada sobre la configuracion
# por defecto de MariaDB en Debian.
COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf

# Copia el script de inicializacion y le otorga permisos de ejecucion (+x)
COPY tools/init_db.sh /usr/local/bin/init_db.sh
RUN chmod +x /usr/local/bin/init_db.sh

# ==============================================================================
# PUERTO INTERNO Y PUNTO DE ENTRADA (PID 1)
# ==============================================================================
# Documenta que el contenedor escucha en el puerto 3306 dentro de la red interna
# (no lo abre al exterior, solo lo expone a otros contenedores de inception_net).
EXPOSE 3306

# Ejecuta el script de arranque usando la forma "exec" (corchetes) para que
# el proceso tome el PID 1 y reciba correctamente las senales SIGTERM de Docker
# al ejecutar "make stop" o "make down".
ENTRYPOINT ["/usr/local/bin/init_db.sh"]