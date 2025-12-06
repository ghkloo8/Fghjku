# Utiliser l'image de base Ubuntu
FROM ubuntu:22.04

# Exposer le port sur lequel NoVNC fonctionne (80 à l'intérieur du conteneur)
EXPOSE 80

# Définir la variable d'environnement pour la résolution d'écran
ENV RESOLUTION=1920x1080

# Mettre à jour les dépôts et installer les paquets nécessaires
RUN apt-get update && \
    apt-get install -y \
    tigervnc-standalone-server \
    tigervnc-viewer \
    x11vnc \
    openbox \
    firefox \
    neofetch \
    kitty \
    supervisor \
    dbus-x11 \
    xorg \
    && apt-get clean

# Créer un utilisateur et définir le mot de passe du serveur VNC
RUN useradd -m -s /bin/bash vncuser && \
    echo "vncuser:vncpassword" | chpasswd && \
    mkdir -p /home/vncuser/.vnc && \
    x11vnc -storepasswd vncpassword /home/vncuser/.vnc/passwd

# Configurer le serveur VNC pour démarrer avec Openbox et Xvfb
RUN mkdir -p /etc/supervisor/conf.d && \
    echo "[program:vncserver]" > /etc/supervisor/conf.d/vncserver.conf && \
    echo "command=/usr/bin/startx" >> /etc/supervisor/conf.d/vncserver.conf && \
    echo "autorestart=true" >> /etc/supervisor/conf.d/vncserver.conf && \
    echo "user=vncuser" >> /etc/supervisor/conf.d/vncserver.conf

# Créer un script de démarrage pour NoVNC
RUN echo "#!/bin/bash\n\
    export DISPLAY=:1\n\
    startx &\n\
    /usr/bin/x11vnc -display :1 -forever -passwd vncpassword -create &\n\
    /usr/bin/novnc --vnc localhost:5901 --listen 80" > /start.sh && \
    chmod +x /start.sh

# Commande pour démarrer NoVNC et le serveur VNC
CMD ["/start.sh"]
