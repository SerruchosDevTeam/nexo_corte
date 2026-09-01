#!/bin/bash

echo "Actualizando todos los repositorios de C.O.R.T.E..."

for d in */ ; do
    # Verifica si es un directorio git
    if [ -d "$d.git" ]; then
        echo "----------------------------------------"
        echo "📥 Actualizando $d"
        cd "$d" || exit
        git pull
        cd ..
    fi
done

echo "----------------------------------------"
echo "✅ Todos los repositorios han sido actualizados."
