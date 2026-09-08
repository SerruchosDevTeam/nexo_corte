#!/bin/bash

echo "Sincronizando repositorios de C.O.R.T.E..."

# IMPORTANTE: estas URLs usan alias definidos en ~/.ssh/config, no "github.com" directo.
# Cada alias apunta a su propia deploy key (una por repo, GitHub no permite reusar
# la misma llave como deploy key en varios repos distintos).
#
# Ejemplo de ~/.ssh/config necesario:
#
# Host github.com-docs
#   HostName github.com
#   User git
#   IdentityFile ~/.ssh/deploy_docs
#   IdentitiesOnly yes
#
# Host github.com-backend
#   HostName github.com
#   User git
#   IdentityFile ~/.ssh/deploy_backend
#   IdentitiesOnly yes
#
# Host github.com-frontend
#   HostName github.com
#   User git
#   IdentityFile ~/.ssh/deploy_frontend
#   IdentitiesOnly yes

REPOS=(
    "git@github.com-docs:SerruchosDevTeam/C.O.R.TE-Documentacion.git"
    "git@github.com-backend:SerruchosDevTeam/C.O.R.T.E.-backend.git"
    "git@github.com-frontend:SerruchosDevTeam/Frontend_C.O.R.T.E.git"
)

for REPO in "${REPOS[@]}"; do
    # Extraer el nombre de la carpeta de la URL (ej. "C.O.R.T.E.-backend")
    FOLDER=$(basename "$REPO" .git)

    if [ -d "$FOLDER/.git" ]; then
        echo "----------------------------------------"
        echo "📥 Actualizando $FOLDER..."

        # Si el repo fue clonado antes por HTTPS, corrige el remote a SSH
        CURRENT_URL=$(git -C "$FOLDER" remote get-url origin 2>/dev/null)
        if [[ "$CURRENT_URL" == https://* ]]; then
            echo "🔧 Remote en HTTPS detectado, cambiando a SSH..."
            git -C "$FOLDER" remote set-url origin "$REPO"
        fi

        git -C "$FOLDER" pull
    else
        echo "----------------------------------------"
        echo "🚀 Clonando $FOLDER por primera vez..."
        git clone "$REPO"
    fi
done

echo "----------------------------------------"
echo "✅ Todos los repositorios han sido sincronizados."