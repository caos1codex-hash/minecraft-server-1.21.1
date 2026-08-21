#!/bin/bash
# ============================================================
# Setup Script - Servidor de Minecraft 1.21.1 (Vanilla)
# Se ejecuta automaticamente al crear el Codespace
# ============================================================

set -e

SERVER_DIR="/home/minecraft/server"
MINECRAFT_VERSION="1.21.1"
JAR_NAME="server.jar"

MC_MANIFEST_URL="https://piston-meta.mojang.com/mc/game/version_manifest_v2.json"

echo "=============================================="
echo "  Minecraft Server Setup v${MINECRAFT_VERSION}"
echo "=============================================="

# Navegar al directorio del servidor
cd "$SERVER_DIR"

# Verificar si el servidor ya esta instalado
if [ -f "$JAR_NAME" ]; then
    echo "[INFO] Servidor ya instalado. Saltando descarga."
    echo "[INFO] Para reinstalar, elimina server.jar y ejecuta este script de nuevo."
    # Verificar que eula.txt exista
    if [ ! -f "eula.txt" ]; then
        echo "eula=true" > eula.txt
        echo "[INFO] eula.txt creado."
    fi
    exit 0
fi

echo "[1/3] Obteniendo URL de descarga para Minecraft ${MINECRAFT_VERSION}..."

# Obtener la URL del servidor desde la API de Mojang
DOWNLOAD_URL=$(curl -s "$MC_MANIFEST_URL" | \
    jq -r --arg version "$MINECRAFT_VERSION" \
    '.versions[] | select(.id == $version) | .url')

if [ -z "$DOWNLOAD_URL" ] || [ "$DOWNLOAD_URL" = "null" ]; then
    echo "[ERROR] No se encontro la version ${MINECRAFT_VERSION} en el manifest."
    exit 1
fi

echo "[2/3] Descargando servidor de Minecraft ${MINECRAFT_VERSION}..."

# Obtener la URL real del JAR del servidor
SERVER_JAR_URL=$(curl -s "$DOWNLOAD_URL" | \
    jq -r '.downloads.server.url')

if [ -z "$SERVER_JAR_URL" ] || [ "$SERVER_JAR_URL" = "null" ]; then
    echo "[ERROR] No se pudo obtener la URL de descarga del servidor."
    exit 1
fi

echo "     URL: ${SERVER_JAR_URL}"
wget -q --show-progress -O "$JAR_NAME" "$SERVER_JAR_URL"

echo "[3/3] Verificando instalacion..."

if [ -f "$JAR_NAME" ]; then
    SIZE=$(du -h "$JAR_NAME" | cut -f1)
    echo "[OK] Servidor descargado exitosamente. Tamano: ${SIZE}"
    
    # Asegurar que eula.txt exista
    if [ ! -f "eula.txt" ]; then
        echo "eula=true" > eula.txt
        echo "[INFO] EULA aceptada."
    fi
    
    echo ""
    echo "=============================================="
    echo "  Instalacion completada!"
    echo "=============================================="
    echo ""
    echo "  Para iniciar el servidor ejecuta:"
    echo "    /home/minecraft/scripts/start.sh"
    echo ""
    echo "  O desde la terminal:"
    echo "    cd /home/minecraft/server"
    echo "    java -Xmx4G -Xms1G -jar server.jar nogui"
    echo ""
else
    echo "[ERROR] La descarga fallo. No se encontro server.jar"
    exit 1
fi
