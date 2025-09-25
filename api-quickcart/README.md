# QuickCart API (Node.js + Express + MySQL)

API básica estilo **PedidosYa** para gestionar:

- **Usuarios**
- **Negocios**
- **Productos**
- **Repartidores**
- **Pedidos** (con detalle)
- **Pagos**

---

##  Stack
- Node.js + Express
- MySQL (mysql2/promise)
- Dotenv
- Nodemon (dev)

---

##  Estructura del proyecto
api-quickcart/
├─ server.js
├─ package.json
├─ .env # (local, no se sube)
├─ .env.example # (plantilla para correr)
├─ test.http # (pruebas con VS Code REST Client)
└─ src/
├─ config/
│ └─ db.js
├─ repositories/
│ ├─ usuarios.repo.js
│ ├─ negocios.repo.js
│ ├─ productos.repo.js
│ ├─ repartidores.repo.js
│ ├─ pedidos.repo.js
│ └─ pagos.repo.js
├─ controllers/
│ ├─ usuarios.controller.js
│ ├─ negocios.controller.js
│ ├─ productos.controller.js
│ ├─ repartidores.controller.js
│ ├─ pedidos.controller.js
│ └─ pagos.controller.js
└─ routes/
├─ usuarios.routes.js
├─ negocios.routes.js
├─ productos.routes.js
├─ repartidores.routes.js
├─ pedidos.routes.js
└─ pagos.routes.js
---

##  Requisitos
- Node.js 18+
- MySQL 8+

---

## Configuración

1. Clonar e instalar dependencias:
   ```bash
   git clone https://github.com/ayancg13/pquickcart.git
   cd pquickcart
   npm install

2. Copiar archivo de entorno:

cp .env.example .env

3. Ajustar credenciales en .env:
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=
DB_NAME=andreadeliverydb
DB_PORT=3306
PORT=3000

4. Iniciar servidor en desarrollo:
npm run dev

//Servidor disponible en: http://localhost:3000//

Endpoints principales

Health: GET /api/health

SQL: GET /api/sql/tables

Usuarios: CRUD en /api/usuarios

Negocios: CRUD en /api/negocios

Productos: CRUD en /api/productos

Repartidores: CRUD en /api/repartidores

Pedidos: CRUD en /api/pedidos

Pagos: CRUD en /api/pagos

Pruebas rápidas

Usar VS Code con la extensión REST Client (test.http ya incluido).

También puedes usar curl o Postman.

Ejemplo test.http:
### HEALTH
GET http://localhost:3000/api/health

### USUARIOS - Crear
POST http://localhost:3000/api/usuarios
Content-Type: application/json

{
  "nombre": "Andrea",
  "email": "andrea-demo@example.com",
  "telefono": "9999-9999",
  "direccion": "Col. Centro",
  "metodo_pago": "efectivo"
}

Modelo de datos (simplificado)
Usuarios (1) ──< (N) Pedidos >── (1) Negocios
                    |
                    └─< (N) Detalle_Pedido >── (1) Productos

Pedidos (1) ──< (N) Pagos
Pedidos (N) ── (1) Repartidores (opcional)

Notas

-Los precios llegan como string desde MySQL; el total se calcula en el repositorio.

-Para crear pedidos necesitas id_usuario, id_negocio y productos existentes.

-Detalle_Pedido.subtotal se genera en MySQL (GENERATED ALWAYS AS).

-Middleware global de 404 y manejo de errores en server.js.
