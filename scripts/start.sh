#!/bin/bash
# ============================================================
# Start Script - Servidor de Minecraft 1.21.1
# Usa screen para ejecutar en segundo plano
# ============================================================

SERVER_DIR="/home/minecraft/server"
JAR_NAME="server.jar"
SESSION_NAME="minecraft"

# Configuracion de RAM (ajusta segun tu Codespace)
# Los Codespaces gratuitos tienen ~4GB RAM
MAX_RAM="3G"
MIN_RAM="1G"

cd "$SERVER_DIR"

# Verificar que el servidor este instalado
if [ ! -f "$JAR_NAME" ]; then
    echo "[ERROR] No se encontro server.jar"
    echo "[INFO] Ejecuta primero: /home/minecraft/scripts/setup-server.sh"
    exit 1
fi

# Verificar EULA
if [ ! -f "eula.txt" ] || ! grep -q "eula=true" eula.txt; then
    echo "eula=true" > eula.txt
    echo "[INFO] EULA aceptada automaticamente."
fi

# Funcion para mostrar ayuda
show_help() {
    echo "=============================================="
    echo "  Minecraft Server 1.21.1 - Control"
    echo "=============================================="
    echo ""
    echo "  Comandos disponibles:"
    echo "    $0 start   - Iniciar el servidor en segundo plano"
    echo "    $0 stop    - Detener el servidor"
    echo "    $0 restart - Reiniciar el servidor"
    echo "    $0 status  - Ver estado del servidor"
    echo "    $0 console - Entrar a la consola del servidor"
    echo "    $0 logs    - Ver los ultimos logs"
    echo ""
    echo "  Accion directa (sin argumentos):"
    echo "    Inicia el servidor en foreground"
    echo ""
}

# Comando: status
show_status() {
    if screen -list | grep -q "$SESSION_NAME"; then
        echo "[OK] El servidor esta EJECUTANDOSE (screen session: $SESSION_NAME)"
    else
        echo "[--] El servidor NO esta ejecutandose."
    fi
}

# Comando: stop
stop_server() {
    if screen -list | grep -q "$SESSION_NAME"; then
        echo "[INFO] Deteniendo el servidor..."
        # Enviar comando /stop al servidor dentro de screen
        screen -S "$SESSION_NAME" -X stuff "/stop\n"
        echo "[INFO] Comando /stop enviado. Esperando cierre..."
        sleep 10
        # Forzar cierre si aun esta corriendo
        if screen -list | grep -q "$SESSION_NAME"; then
            echo "[WARN] Forzando cierre..."
            screen -S "$SESSION_NAME" -X quit
        fi
        echo "[OK] Servidor detenido."
    else
        echo "[--] El servidor no esta ejecutandose."
    fi
}

# Comando: start (segundo plano)
start_background() {
    if screen -list | grep -q "$SESSION_NAME"; then
        echo "[WARN] El servidor ya esta ejecutandose."
        show_status
        return
    fi
    echo "[INFO] Iniciando servidor en segundo plano..."
    echo "       RAM: ${MIN_RAM} - ${MAX_RAM}"
    echo "       Usa '$0 console' para ver la consola"
    echo "       Usa '$0 stop' para detener"
    echo ""
    screen -dmS "$SESSION_NAME" bash -c "java -Xmx${MAX_RAM} -Xms${MIN_RAM} -XX:+UseG1GC -XX:+ParallelRefProcEnabled -XX:MaxGCPauseMillis=200 -XX:+UnlockExperimentalVMOptions -XX:+DisableExplicitGC -XX:G1NewSizePercent=30 -XX:G1MaxNewSizePercent=40 -XX:G1HeapRegionSize=8M -XX:G1ReservePercent=20 -XX:G1HeapWastePercent=5 -XX:G1MixedGCCountTarget=4 -XX:InitiatingHeapOccupancyPercent=15 -XX:G1MixedGCLiveThresholdPercent=90 -XX:G1RSetUpdatingPauseTimePercent=5 -SurvivorRatio=32 -XX:+PerfDisableSharedMem -XX:MaxTenuringThreshold=1 -Dusing.aikars.flags=https://mcflags.emc.gs -Daikars.new.flags=true -jar $JAR_NAME nogui"
    sleep 3
    show_status
}

# Comando: console
attach_console() {
    if screen -list | grep -q "$SESSION_NAME"; then
        echo "[INFO] Conectando a la consola... (Ctrl+A, D para desconectar)"
        screen -r "$SESSION_NAME"
    else
        echo "[ERROR] El servidor no esta ejecutandose."
    fi
}

# Comando: logs
show_logs() {
    if [ -f "logs/latest.log" ]; then
        tail -n 50 logs/latest.log
    else
        echo "[INFO] No hay logs disponibles aun."
    fi
}

# Comando: restart
restart_server() {
    echo "[INFO] Reiniciando servidor..."
    stop_server
    sleep 3
    start_background
}

# ============ MAIN ============
case "${1:-}" in
    start)
        start_background
        ;;
    stop)
        stop_server
        ;;
    restart)
        restart_server
        ;;
    status)
        show_status
        ;;
    console)
        attach_console
        ;;
    logs)
        show_logs
        ;;
    -h|--help|help)
        show_help
        ;;
    "")
        # Sin argumentos: ejecutar en foreground
        echo "=============================================="
        echo "  Minecraft Server 1.21.1"
        echo "  RAM: ${MIN_RAM} - ${MAX_RAM}"
        echo "  Presiona Ctrl+C para detener"
        echo "=============================================="
        echo ""
        exec java -Xmx${MAX_RAM} -Xms${MIN_RAM} \
            -XX:+UseG1GC -XX:+ParallelRefProcEnabled -XX:MaxGCPauseMillis=200 \
            -XX:+UnlockExperimentalVMOptions -XX:+DisableExplicitGC \
            -XX:G1NewSizePercent=30 -XX:G1MaxNewSizePercent=40 \
            -XX:G1HeapRegionSize=8M -XX:G1ReservePercent=20 \
            -XX:G1HeapWastePercent=5 -XX:G1MixedGCCountTarget=4 \
            -XX:InitiatingHeapOccupancyPercent=15 -XX:G1MixedGCLiveThresholdPercent=90 \
            -XX:G1RSetUpdatingPauseTimePercent=5 -SurvivorRatio=32 \
            -XX:+PerfDisableSharedMem -XX:MaxTenuringThreshold=1 \
            -Dusing.aikars.flags=https://mcflags.emc.gs \
            -Daikars.new.flags=true \
            -jar "$JAR_NAME" nogui
        ;;
    *)
        echo "Comando desconocido: $1"
        show_help
        exit 1
        ;;
esac
