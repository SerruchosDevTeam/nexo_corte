#!/bin/bash

echo "Sincronizando repositorios de C.O.R.T.E..."

# Lista de repositorios
REPOS=(
    "https://github.com/SerruchosDevTeam/C.O.R.TE-Documentacion"
    "https://github.com/SerruchosDevTeam/C.O.R.T.E.-backend"
    "https://github.com/SerruchosDevTeam/Frontend_C.O.R.T.E"
)

for REPO in "${REPOS[@]}"; do
    # Extraer el nombre de la carpeta de la URL (ej. "C.O.R.T.E.-backend")
    FOLDER=$(basename "$REPO" .git)
    
    if [ -d "$FOLDER/.git" ]; then
        echo "----------------------------------------"
        echo "📥 Actualizando $FOLDER..."
        cd "$FOLDER" || exit
        git pull
        cd ..
    else
        echo "----------------------------------------"
        echo "🚀 Clonando $FOLDER por primera vez..."
        git clone "$REPO"
    fi
done

echo "----------------------------------------"
echo "✅ Todos los repositorios han sido sincronizados."
