# Pizzería — Sistema de Gestión

Sistema web completo para gestionar una pizzería: productos, clientes, pedidos, pagos y reportes.

## Requisitos

- **Docker** (opcional pero recomendado) — [Descargar Docker](https://www.docker.com/get-started)
- O bien **Node.js 20+** si prefieres ejecutarlo sin Docker

## Opción 1: Ejecutar con Docker (recomendado)

### Paso 1: Construir y levantar el contenedor

```bash
docker compose up --build
```

### Paso 2: Abrir en el navegador

```
http://localhost:4173
```

### Paso 3: Detener el contenedor

```bash
docker compose down
```

### Comandos útiles de Docker

```bash
# Construir la imagen
docker build -t pizzeria-app .

# Ejecutar sin compose
docker run -p 4173:4173 --name pizzeria pizzeria-app

# Ver contenedores activos
docker ps

# Detener y eliminar
docker stop pizzeria
docker rm pizzeria
```

---

## Opción 2: Ejecutar sin Docker (Node.js)

### Instalar dependencias

```bash
npm install
```

### Modo desarrollo

```bash
npm run dev
```

Abrir: `http://localhost:5173`

### Modo producción (build)

```bash
npm run build
npm run preview
```

---

## Estructura del Proyecto

```
pizzeria-app/
├── src/
│   ├── components/        # Componentes reutilizables (Layout, Modal, UI)
│   ├── pages/             # Páginas (Dashboard, Products, Customers, Orders, etc.)
│   ├── lib/               # Utilidades (supabase, tipos, formato)
│   ├── store/             # Estado global (Zustand)
│   ├── App.tsx            # Rutas principales
│   └── main.tsx           # Punto de entrada
├── supabase/
│   └── migrations/        # Migraciones de base de datos
├── docs/                  # Documentación
│   ├── REQUISITOS.md      # Documento de requisitos
│   ├── ER-DIAGRAM.md      # Diagrama entidad-relación
│   └── VIDEO-GUIA.md      # Guía para video de presentación
├── Dockerfile             # Imagen Docker multi-stage
├── docker-compose.yml     # Orquestación Docker
├── .dockerignore          # Archivos excluidos en Docker
├── package.json
├── vite.config.ts
├── tailwind.config.js
└── tsconfig.json
```

## Funcionalidades

| Módulo | Funciones |
|--------|-----------|
| Login | Registro, inicio de sesión, cierre de sesión |
| Dashboard | Ingresos, pedidos, clientes, ganancia neta, productos más vendidos |
| Productos | CRUD completo, búsqueda, filtro por categoría, margen de ganancia |
| Clientes | CRUD completo, búsqueda por nombre/teléfono/email |
| Pedidos | CRUD completo, carrito de productos, búsqueda, filtro por estado |
| Pagos | Registro de pagos, múltiples métodos, pedidos pendientes |
| Reportes | Filtros por fecha, ventas por día/categoría, rentabilidad, gastos |

## Tecnologías

- **Frontend:** React 18 + TypeScript + Tailwind CSS + Vite
- **Backend:** Supabase (PostgreSQL + Auth + RLS)
- **Estado:** Zustand
- **Iconos:** Lucide React
- **Notificaciones:** React Hot Toast
- **Contenedor:** Docker + docker-compose

## Nota

La base de datos (Supabase) ya está configurada y conectada. Las credenciales están en el archivo `.env`. Al ejecutar con Docker, la app se conecta automáticamente a la base de datos en la nube — no necesitas instalar PostgreSQL localmente.
