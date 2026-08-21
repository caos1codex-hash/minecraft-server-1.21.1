# Minecraft 1.21.1 - GitHub Codespaces

Servidor de Minecraft Vanilla 1.21.1 configurado para ejecutarse en GitHub Codespaces.

---

## Requisitos previos

- Cuenta de GitHub
- Token de acceso personal de GitHub (con permisos `repo` y `codespace`)
- [gh](https://cli.github.com/) CLI instalado (opcional pero recomendado)

---

## Paso 1: Subir el proyecto a GitHub

Crea un repositorio y sube estos archivos. Desde tu terminal local:

```bash
# Inicializar repositorio
cd minecraft-codespace
git init
git add .
git commit -m "Minecraft 1.21.1 Codespace setup"

# Crear repositorio en GitHub (usando tu token)
# Reemplaza TU_TOKEN con tu GitHub Personal Access Token
export GH_TOKEN="TU_TOKEN"

# Con gh CLI
gh repo create minecraft-server --private --source=. --push

# O manualmente: crea el repo en github.com y luego:
git remote add origin https://x-access-token:${GH_TOKEN}@github.com/TU_USUARIO/minecraft-server.git
git branch -M main
git push -u origin main
```

---

## Paso 2: Crear el Codespace

### Opcion A: Desde la web

1. Ve a tu repositorio en GitHub
2. Haz clic en **Code** > **Codespaces** tab
3. Haz clic en **Create codespace on main**
4. Espera a que se construya (~2-3 minutos)

### Opcion B: Desde la terminal con gh CLI

```bash
export GH_TOKEN="TU_TOKEN"
gh codespace create -r TU_USUARIO/minecraft-server --machine basic-linux32gb
```

> **Nota**: Para un servidor de Minecraft se recomienda al menos el plan de **4 cores / 16GB RAM** (`standard-linux32gb` o superior). Los Codespaces gratuitos usan `basic-linux32gb` (2 cores / 8GB RAM) que funciona pero con limitaciones.

---

## Paso 3: Iniciar el servidor

Una vez que el Codespace este listo, el servidor se descarga automaticamente. Luego:

### Iniciar en segundo plano (recomendado)

```bash
/home/minecraft/scripts/start.sh start
```

### Ver la consola del servidor

```bash
/home/minecraft/scripts/start.sh console
```
> Para salir de la consola sin detener el servidor: presiona `Ctrl+A` luego `D`

### Ver logs

```bash
/home/minecraft/scripts/start.sh logs
```

### Detener el servidor

```bash
/home/minecraft/scripts/start.sh stop
```

### Reiniciar el servidor

```bash
/home/minecraft/scripts/start.sh restart
```

---

## Paso 4: Conectarse al servidor

### Obtener la direccion del Codespace

En la terminal del Codespace ejecuta:

```bash
echo $CODESPACE_NAME
```

El servidor sera accesible en:

```
${CODESPACE_NAME}-25565.app.github.dev
```

O puedes ver el puerto forwarding en VS Code:
1. Haz clic en la pestana **Ports** en la parte inferior
2. El puerto 25565 deberia aparecer con una URL
3. Haz clic en el icono de enlace para copiar la direccion

### Conectarse desde Minecraft

1. Abre Minecraft Java Edition 1.21.1
2. Ve a **Multijugador** > **Agregar servidor"
3. Ingresa la direccion: `<TU_CODESPACE>-25565.app.github.dev`
4. Desmarca **"Server Resource Packs"** si no tienes packs personalizados
5. Haz clic en **Unirse al servidor"

---

## Comandos utiles del servidor

Una vez dentro de la consola del servidor puedes usar estos comandos:

| Comando | Descripcion |
|---------|-------------|
| `/op <nombre>` | Dar permisos de administrador |
| `/gamemode creative` | Cambiar a modo creativo |
| `/gamemode survival` | Cambiar a modo supervivencia |
| `/time set day` | Establecer de dia |
| `/weather clear` | Limpiar el clima |
| `/tp <x> <y> <z>` | Teleportarse |
| `/give <jugador> <item>` | Dar items |
| `/stop` | Detener el servidor |
| `/whitelist add <nombre>` | Agregar a whitelist |
| `/difficulty peaceful` | Cambiar dificultad |

---

## Estructura de archivos

```
minecraft-codespace/
+-- .devcontainer/
|   +-- devcontainer.json    # Configuracion del Codespace
|   +-- Dockerfile           # Imagen Docker con Java 21
+-- scripts/
|   +-- setup-server.sh      # Descarga e instala el servidor
|   +-- start.sh             # Inicia/Controla el servidor
+-- server.properties        # Configuracion del servidor
+-- eula.txt                 # Aceptacion de la EULA
+-- README.md                # Este archivo
```

---

## Configuracion importante

### `server.properties` clave

| Propiedad | Valor por defecto | Descripcion |
|-----------|-------------------|-------------|
| `online-mode` | `false` | Permite unirse sin cuenta premium |
| `max-players` | `20` | Maximo de jugadores simultaneos |
| `difficulty` | `normal` | Dificultad del juego |
| `pvp` | `true` | Permite combate entre jugadores |
| `view-distance` | `8` | Distancia de renderizado |
| `motd` | Personalizado | Mensaje del servidor |

### RAM del servidor

Edita `scripts/start.sh` para ajustar la RAM:

```bash
MAX_RAM="3G"  # Maximo (ajustar segun tu Codespace)
MIN_RAM="1G"  # Minimo
```

> **Codespace de 8GB**: MAX_RAM=3G
> **Codespace de 16GB**: MAX_RAM=6G
> **Codespace de 32GB**: MAX_RAM=12G

---

## Limitaciones de GitHub Codespaces

- Los Codespaces gratuitos se **detienen tras 30 minutos de inactividad**
- El almacenamiento se **elimina al eliminar el Codespace** (usa un volumen persistente para los datos del mundo)
- El rendimiento depende del tipo de maquina seleccionada
- La latencia puede ser alta dependiendo de tu ubicacion

### Persistencia de datos (opcional)

Para que tu mundo no se borre al detener el Codespace, agrega esto a `devcontainer.json`:

```json
"mounts": [
  "source=minecraft-world,target=/home/minecraft/server/world,type=volume"
]
```

---

## Solucion de problemas

### El servidor no inicia
```bash
# Verificar Java
java -version

# Verificar el JAR
ls -la /home/minecraft/server/server.jar

# Reinstalar
rm /home/minecraft/server/server.jar
/home/minecraft/scripts/setup-server.sh
```

### No puedo conectarme
- Verifica que el puerto 25565 este forwardeado (pestana Ports)
- Verifica que `server-ip=0.0.0.0` en server.properties
- Verifica que `online-mode=false` si no tienes cuenta premium

### El Codespace se detiene solo
- Esto ocurre tras 30 min de inactividad en el plan gratuito
- Considera un plan de pago de GitHub para sesiones mas largas

---

## Licencia

Minecraft es propiedad de Mojang Studios. Este proyecto es solo una configuracion de entorno para facilitar el despliegue.
