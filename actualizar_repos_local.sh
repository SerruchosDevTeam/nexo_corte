#!/bin/bash

echo "Sincronizando repositorios de C.O.R.T.E (Local - HTTPS)..."

REPOS=(
    "https://github.com/SerruchosDevTeam/C.O.R.TE-Documentacion.git"
    "https://github.com/SerruchosDevTeam/C.O.R.T.E.-backend.git"
    "https://github.com/SerruchosDevTeam/Frontend_C.O.R.T.E.git"
)

for REPO in "${REPOS[@]}"; do
    # Extraer el nombre de la carpeta de la URL (ej. "C.O.R.T.E.-backend")
    FOLDER=$(basename "$REPO" .git)

    if [ -d "$FOLDER/.git" ]; then
        echo "----------------------------------------"
        echo "📥 Actualizando $FOLDER..."

        # Asegurarse de que el remote use HTTPS
        CURRENT_URL=$(git -C "$FOLDER" remote get-url origin 2>/dev/null)
        if [[ "$CURRENT_URL" != https://* ]]; then
            echo "🔧 Remote no es HTTPS, cambiando a HTTPS..."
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
echo "✅ Todos los repositorios han sido sincronizados (modo local)."
