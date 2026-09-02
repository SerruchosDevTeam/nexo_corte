# Instalación y Desarrollo Local — Proyecto C.O.R.T.E.

Esta es la **guía oficial y única** para levantar el ecosistema completo en tu máquina.
Si buscas el despliegue en el servidor del taller, eso está en el [README.md](./README.md#despliegue-servidor-del-taller-info282) — el compose raíz **no** es para desarrollo local.

---

## ¿Cómo funciona el ecosistema?

```
┌──────────┐        HTTP         ┌───────────┐       Prisma       ┌────────┐
│ Navegador│ ──────────────────► │  Next.js  │                    │        │
│          │                     │ (frontend)│                    │        │
└──────────┘                     └─────┬─────┘                    │        │
                                       │ NEXT_PUBLIC_API_URL      │        │
                                       ▼                          │        │
                                 ┌───────────┐      TCP 3306      │ MySQL  │
                                 │  Express  │ ─────────────────► │  8.0   │
                                 │ (backend) │ ◄───────────────── │ (Docker)│
                                 └───────────┘                    └────────┘
                                  localhost:3001                   localhost:3306
```

| Componente | Tecnología | Puerto | Cómo corre en desarrollo |
|---|---|---|---|
| Frontend | Next.js 14 + pnpm | `3000` | Nativo (`pnpm dev`) con hot-reload |
| Backend | Express 5 + TypeScript + Prisma | `3001` | Nativo (`npm run dev`) con hot-reload |
| Base de datos | MySQL 8.0 | `3306` | **Docker** (único contenedor necesario) |

**¿Por qué híbrido?** Backend y frontend corren nativos para tener recarga en caliente
(cada cambio se refleja al guardar, sin rebuilds). Solo la BD va en Docker porque no
necesitas modificarla — y así nadie tiene que instalar MySQL a mano.

**Flujo de una petición:** el navegador carga la app desde Next.js (`:3000`) → el
frontend llama a la API en la URL definida en `NEXT_PUBLIC_API_URL` → Express (`:3001`)
procesa la lógica y consulta MySQL (`:3306`) vía Prisma → responde JSON al frontend.

---

## Requisitos previos

| Herramienta | Versión mínima | Verificar con |
|---|---|---|
| Node.js | 18+ | `node --version` |
| npm | 9+ | `npm --version` |
| pnpm | 9+ | `pnpm --version` (si no: `npm install -g pnpm`) |
| Docker | 24+ | `docker --version` (el daemon debe estar **corriendo**) |

---

## Paso 0 — Obtener el código

Todos los repos se gestionan desde este directorio nexo. Para actualizarlos a la
última versión de su rama principal:

```bash
./actualizar_repos.sh
```

---

## Paso 1 — Base de datos (Docker)

Desde la carpeta `Base de datos/`:

```bash
cd "Base de datos"
cp .env.example .env     # solo la primera vez
docker compose up -d
```

**Qué acaba de pasar:**
- Se levanta MySQL 8.0 como contenedor `corte_mysql`, accesible en `localhost:3306`.
- La **primera vez**, ejecuta automáticamente los scripts SQL de `Base de datos/init/`
  (MySQL solo corre `docker-entrypoint-initdb.d` cuando el volumen está vacío).
- Los datos persisten en el volumen `corte_mysql_data` aunque detengas el contenedor.
- El healthcheck tarda ~30 s la primera vez (`start_period`): es normal.

Verificar que esté lista:

```bash
docker ps --filter name=corte_mysql   # debe decir (healthy)
```

---

## Paso 2 — Backend (nativo, hot-reload)

Desde la carpeta `C.O.R.T.E.-backend/`:

```bash
cd C.O.R.T.E.-backend
npm install
cp .env.example .env     # solo la primera vez
npm run db:push          # crea/sincroniza las tablas según prisma/schema.prisma

npm run db:seed          # puebla la BD con los 23 pallets de prueba
npm run dev

npx prisma studio        # Para revisar si se crearon
```

**Qué acaba de pasar:**
- El `.env` del backend apunta a `localhost:3306` (la BD del paso 1) y habilita CORS
  para `http://localhost:3000` (el frontend del paso 3).
- `db:push` sincroniza el schema de Prisma con MySQL; `db:seed` carga datos de prueba.
- `npm run dev` ejecuta `tsx watch`: el servidor **se reinicia solo** cada vez que
  guardas un archivo. API disponible en `http://localhost:3001`.

Verificar:

```bash
curl http://localhost:3001/health        # {"status":"ok",...}
curl http://localhost:3001/api/pallets   # lista de pallets de prueba
```

---

## Paso 3 — Frontend (nativo, hot-reload)

Desde la carpeta `Frontend_C.O.R.T.E/`:

```bash
cd Frontend_C.O.R.T.E
pnpm install
pnpm dev
```

**Requisito previo (solo la primera vez):** crear el archivo `.env.local` en esa
carpeta con este contenido:

```env
NEXT_PUBLIC_API_URL=http://localhost:3001
```

**Qué acaba de pasar:**
- Next.js levanta en `http://localhost:3000` con recarga en caliente.
- `.env.local` le dice al frontend **dónde está la API**: tu backend local.
  Next.js carga este archivo automáticamente y tiene prioridad sobre
  `.env.production` (que apunta al servidor del taller). Está en `.gitignore`:
  es personal de cada máquina, no se commitea.
- Sin este archivo, el frontend en desarrollo pegaría contra la API de producción.

Abre **http://localhost:3000** en el navegador: la app debe cargar y mostrar los
pallets de prueba que sembraste en el paso 2.

---

## Comandos útiles del día a día

```bash
# Detener / levantar la BD (los datos persisten)
cd "Base de datos" && docker compose down
cd "Base de datos" && docker compose up -d

# Ver logs de MySQL
docker logs corte_mysql

# Explorar la BD con interfaz visual (desde C.O.R.T.E.-backend)
npm run db:studio        # Prisma Studio en http://localhost:5555

# Re-sincronizar tablas tras cambiar prisma/schema.prisma
npm run db:push

# Resetear la BD desde cero (BORRA todos los datos y vuelve a correr init/)
cd "Base de datos" && docker compose down -v && docker compose up -d
# luego, desde C.O.R.T.E.-backend:
npm run db:push && npm run db:seed
```

---

## Solución de problemas

| Síntoma | Causa probable | Solución |
|---|---|---|
| `docker compose up` falla al conectar con Docker | El daemon no está corriendo | Abrir Docker Desktop y esperar a que inicie |
| Backend: `Can't reach database server at localhost:3306` | La BD no está levantada | Paso 1: `docker compose up -d` en `Base de datos/` |
| Backend: tablas vacías o errores de Prisma | Falta sincronizar el schema | `npm run db:push && npm run db:seed` |
| Frontend carga pero no muestra datos | Falta `.env.local` o la API no responde | Crear `.env.local` (paso 3) y verificar `curl localhost:3001/health` |
| Frontend pega contra producción | `.env.local` no existe | Crearlo: Next prioriza `.env.local` sobre `.env.production` |
| Puerto 3306/3001/3000 ocupado | Otro proceso usando el puerto | Detener el proceso o cambiar el puerto en el `.env` correspondiente |
| Los scripts de `init/` no corrieron | El volumen ya existía (MySQL solo los corre con volumen vacío) | Resetear la BD: `docker compose down -v && docker compose up -d` |

---

## ¿Y si quiero el backend en Docker?

El flujo oficial de desarrollo es el híbrido (pasos 1-3: backend **nativo** con hot-reload).
Pero el `docker-compose.yml` de `C.O.R.T.E.-backend/` también incluye el servicio
`backend` containerizado, que sirve para dos casos puntuales:

**Caso 1 — Probar el build de producción localmente.** Verifica que el Dockerfile
compila y arranca exactamente igual que en el servidor del taller, sin levantar el
stack completo del nexo (que no publica puertos). Es tu "prueba de despliegue en
miniatura":

```bash
cd C.O.R.T.E.-backend
docker compose up -d --build
curl http://localhost:3001/health   # {"status":"ok",...}
```

**Caso 2 — Desarrollar sin Node.js instalado.** Si solo trabajas en el frontend y
necesitas la API corriendo, todo (Node, npm, Prisma) queda dentro del contenedor:
mismo comando de arriba, y la API queda en `http://localhost:3001`.

**Importante:** en este modo **no hay hot-reload** — cada cambio en el código del
backend requiere `docker compose up -d --build` de nuevo. Por eso no es el flujo
recomendado para programar features.

Para volver al flujo normal:

```bash
cd C.O.R.T.E.-backend
docker compose down     # detiene el backend containerizado (la BD puede quedar arriba)
npm run dev             # backend nativo con hot-reload
```

---

## Endpoints de la API

* `GET    /health` — Verificación de estado del servidor
* `GET    /api/pallets` — Listar todos los pallets
* `POST   /api/pallets` — Registrar nuevo pallet
* `PATCH  /api/pallets/:id` — Actualizar pallet
* `POST   /api/pallets/:id/despacho` — Despachar pallet
* `GET    /api/actividad` — Historial de actividades
* `POST   /api/actividad` — Registrar actividad
* `GET    /api/config` — Obtener configuración FIFO y temperaturas
* `PUT    /api/config` — Actualizar configuración
* `GET    /api/temperatura` — Última lectura del sensor
