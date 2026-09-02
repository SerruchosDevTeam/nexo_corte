# Proyecto C.O.R.T.E. - Nexo Central

Esta carpeta actúa como un directorio central (nexo) para todos los repositorios relacionados con el Proyecto C.O.R.T.E. Esto te permitirá tener todo el código y documentación en un solo lugar y facilitar tu flujo de trabajo.

## Repositorios Incluidos

Los siguientes repositorios han sido clonados en este directorio:

1. **[C.O.R.TE-Documentacion](./C.O.R.TE-Documentacion)**: Repositorio de documentación.
2. **[C.O.R.T.E.-backend](./C.O.R.T.E.-backend)**: Backend del proyecto.
3. **[Frontend_C.O.R.T.E](./Frontend_C.O.R.T.E)**: Frontend del proyecto.

## Scripts Útiles

Para facilitar el uso, puedes usar el script incluido `actualizar_repos.sh` para hacer un `git pull` de la rama principal de los tres repositorios a la vez.

Para ejecutarlo, simplemente abre la terminal en esta carpeta y corre:
```bash
./actualizar_repos.sh
```

## Despliegue (servidor del taller INFO282)

El `docker-compose.yml` de esta carpeta es **solo para producción** en el servidor del curso (Caddy enruta el tráfico a los contenedores por su nombre dentro de la red compartida, sin publicar puertos al host).

```bash
# Despliegue:
cp .env.example .env   # ajustar valores si es necesario
docker compose up -d --build
```

> **Nota:** la red `red_taller_software` ya existe en el servidor del taller (Caddy corre en ella). Solo si alguna vez no existe (pruebas locales, otro servidor), créala con `docker network create red_taller_software`.

## Desarrollo local

El compose raíz **no sirve para desarrollo local** (no publica puertos). Para levantar
todo el ecosistema en tu máquina (BD en Docker + backend y frontend nativos con
hot-reload), sigue la guía oficial: **[INSTALACION.md](./INSTALACION.md)**
