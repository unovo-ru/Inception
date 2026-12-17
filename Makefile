# Nombre del proyecto para agrupar contenedores, redes, volumenes y Docker
NAME = inception

# Ruta al archivo principal que orquesta todos los contenedores
COMPOSE_FILE = ./srcs/docker-compose.yml

# Rutas fisicas en la VM (Host) donde persistiran los datos al cerrar el Docker.
# El subject exige que los volumenes apunten a /home/<login>/data
DATA_DIR = /home/unovo-ru/data
DB_DIR = $(DATA_DIR)/mariadb
WP_DIR = $(DATA_DIR)/wordpress


# ==============================================================================
# REGLAS PRINCIPALES DE EJECUCION (CICLO DE VIDA)
# ==============================================================================

# Regla por defecto al ejecutar "make", llamaremos a la regla "up"
all: up

# Crear las carpetas fisicas en la VM (si no existen) y levantar la estructura:
# - mkdir -p: esto crea el directorio padre e hijos sin dar error si existieran
# - docker compose -f: especifica que archivo docker-compose.yml usar
# - up --build -d: construye las imagenes desde sus Dockerfiles (--build) y
# arranca los contenedores en segundo plano (-d / detached) liberando la terminal.
up:
	@mkdir -p $(DB_DIR) $(WP_DIR)
	@docker compose --env-file ./srcs/.env -f $(COMPOSE_FILE) -p $(NAME) up --build -d

# Detiene los contenedores en ejecucion sin borrar ni imagenes ni datos.
# Util para pausar el proyecto sin perdida de datos (base de datos y usuarios creados).
stop:
	@docker compose -f $(COMPOSE_FILE) -p $(NAME) stop

# ==============================================================================
# REGLAS DE LIMPIEZA Y RECONSTRUCCION
# ==============================================================================

# Detiene y elimina contenedores y la red interna creada por el DCompose
# pero mantiene intactos los volumenes e imagenes
down:
	@docker compose -f $(COMPOSE_FILE) -p $(NAME) down

# Limpieza intermedia: ejecuta "down" y ademas borra las imagenes y volumenes
# asociados al compose (-v --rmi all), pero conserva tus carpetas fisicas en /home.
clean:
	@docker compose -f $(COMPOSE_FILE) -p $(NAME) down -v --rmi all

# LIMPIEZA TOTAL
# 1: Ejecutamos "clean" para eliminar contenedores, redes, volumenes Docker e imagenes
# 2: docker system prune -af: borra cyalqueir cache creado en la construccion asi como
#		imagenes huerfanas
# 3: sudo rm -rf $(DATA_DIR): elimina las carpetas fisicas de datos de la VM
#		(asi la proxima vez que se levate el docker se crea la base de datos desde cero)
fclean: clean
	@docker system prune -af
	@sudo rm -rf $(DATA_DIR)

# Reconstruye todo el proyecto de principio a fin
re: fclean all

# ==============================================================================
# REGLAS DE DIAGNOSTICO (UTILES EN DESARROLLO Y EVALUACION)
# ==============================================================================

# Muestra los logs en tiempo real de todo los contenedores (salir con Crtl + C).
# Muy util para depurar errores de arranqye en AmriaDb, Wordpress o NGINX.
logs:
	@docker compose -f $(COMPOSE_FILE) -p $(NAME) logs -f

.PHONY: all up re clean fclean logs start stop down