#!/usr/bin/env bash
set -euo pipefail

echo "🔧 Configuration de XQuartz pour Docker..."

# 1) S'assurer que XQuartz accepte les connexions réseau (TCP)
echo "Configuration des préférences XQuartz..."
defaults write org.xquartz.X11 nolisten_tcp -int 0 || true

# 2) Arrêter XQuartz s'il est en cours d'exécution
echo "Arrêt de XQuartz..."
pkill -f "Xquartz" 2>/dev/null || true
pkill -f "quartz-wm" 2>/dev/null || true
sleep 2

# 3) Redémarrer XQuartz
echo "Redémarrage de XQuartz avec les nouvelles options..."
open -a XQuartz

# Attendre que XQuartz démarre
echo "Attente du démarrage de XQuartz (10 secondes)..."
sleep 10

# 4) Créer le répertoire X11 socket si nécessaire
sudo mkdir -p /tmp/.X11-unix 2>/dev/null || true
sudo chmod 1777 /tmp/.X11-unix 2>/dev/null || true

# 5) Autoriser l'hôte Docker à se connecter à ton serveur XQuartz
echo "Autorisation des connexions X11..."
if command -v xhost >/dev/null 2>&1; then
    xhost + 127.0.0.1 2>/dev/null || true
    xhost + host.docker.internal 2>/dev/null || true
    xhost +local: 2>/dev/null || true
elif [ -f "/opt/X11/bin/xhost" ]; then
    /opt/X11/bin/xhost + 127.0.0.1 2>/dev/null || true
    /opt/X11/bin/xhost + host.docker.internal 2>/dev/null || true
    /opt/X11/bin/xhost +local: 2>/dev/null || true
else
    echo "⚠️  Commande xhost introuvable"
fi

# 6) Vérifier que DISPLAY est défini
echo "DISPLAY actuel: ${DISPLAY:-non défini}"

# 7) Vérifier que XQuartz accepte les connexions TCP
echo "Vérification du processus XQuartz..."
ps aux | grep -v grep | grep Xquartz || echo "XQuartz n'est pas encore démarré"

echo ""
echo "✅ XQuartz configuré et redémarré."
echo "⏳ Attendre quelques secondes puis lancer: docker compose up"
echo ""
echo "💡 IMPORTANT: Vérifiez que dans XQuartz > Preferences > Security,"
echo "   la case 'Allow connections from network clients' est cochée!"sh
set -euo pipefail

# 1) S'assurer que XQuartz accepte les connexions réseau (TCP)
# (il faut avoir coché "Allow connections from network clients" dans
# XQuartz > Preferences > Security, puis relancer XQuartz).
# Les deux lignes ci-dessous forcent le même réglage côté defaults macOS :
defaults write org.xquartz.X11 nolisten_tcp -int 0 || true

# 2) Autoriser l'hôte Docker à se connecter à ton serveur XQuartz
#  - 127.0.0.1 (localhost)
#  - 192.168.65.2 est l’IP courante de la VM Docker Desktop (souvent utilisée)
#    Si besoin, ajoute d'autres IP avec `xhost + <IP>`
/usr/X11/bin/xhost + 127.0.0.1
/usr/X11/bin/xhost + 192.168.65.2 || true

echo "✅ XQuartz prêt. Lance maintenant:  docker compose up"