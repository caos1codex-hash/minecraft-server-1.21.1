FROM ubuntu:24.04

# Evitar interactividad en apt
ENV DEBIAN_FRONTEND=noninteractive

# Instalar dependencias necesarias
RUN apt-get update && apt-get install -y \
    openjdk-21-jre-headless \
    wget \
    curl \
    jq \
    unzip \
    screen \
    sudo \
    git \
    && rm -rf /var/lib/apt/lists/*

# Verificar instalacion de Java
RUN java -version

# Crear usuario para Minecraft (no ejecutar como root)
RUN useradd -m -s /bin/bash minecraft

# Crear directorio del servidor
RUN mkdir -p /home/minecraft/server && \
    chown -R minecraft:minecraft /home/minecraft/server

# Establecer directorio de trabajo
WORKDIR /home/minecraft/server

# Copiar scripts de instalacion y inicio
COPY --chown=minecraft:minecraft scripts/ /home/minecraft/scripts/
RUN chmod +x /home/minecraft/scripts/*.sh

# Copiar configuracion del servidor
COPY --chown=minecraft:minecraft server.properties /home/minecraft/server/
COPY --chown=minecraft:minecraft eula.txt /home/minecraft/server/

# Exponer puerto por defecto de Minecraft
EXPOSE 25565

# Configurar el entrypoint
CMD ["/home/minecraft/scripts/start.sh"]
