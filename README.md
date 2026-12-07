# Aprobación de gastos con tarjeta

Flujo de rendición y aprobación de compras con tarjeta corporativa. **Datos 100 % ficticios.**
Una persona rinde una compra; según reglas configurables (monto y categoría) pasa por su jefatura y/o por finanzas; todo queda en un historial inmutable.

- `api/` — Rails 8 (modo API), PostgreSQL, RSpec.
- `web/` — SvelteKit (Svelte 5) que actúa como BFF: guarda el token de sesión en una cookie `httpOnly`, así el navegador nunca lo ve.

## Estados

```
draft ──enviar──▶ pending_approval ──aprobar (último paso)──▶ approved
                    │   ▲  └─aprobar (paso intermedio)─▶ pending_approval
                    │   └──────── reenviar ─────────────┐
                    ├─rechazar──▶ rejected               │
                    └─pedir información──▶ needs_info ───┘
```
`approved` y `rejected` son finales. Un gasto rechazado libera la compra para volver a rendirla.

## Ejecutar

```bash
cd api && bin/setup --skip-server && bin/rails db:seed && bin/rails s   # :3000
cd web && npm ci && npm run dev                                          # :5173
```

Usuarios (clave `demo1234`): `diego.soto@ejemplo.cl` y `valentina.mora@ejemplo.cl` (empleados),
`camila.rojas@ejemplo.cl` y `joaquin.perez@ejemplo.cl` (jefaturas), `paula.finanzas@ejemplo.cl`, `marcos.finanzas@ejemplo.cl` (finanzas), `admin@ejemplo.cl`.
En modo demo, el botón «Simular compra» crea una compra de tarjeta ficticia.

## Pruebas

```bash
cd api && bundle exec rspec          # 86 ejemplos
cd web && npm run check && npm test  # tipos + unitarias
cd web && npm run storybook        # catálogo de componentes (:6006)
cd web && npx playwright test        # e2e (requiere api y web corriendo)
```

Más detalle en [docs/decisiones.md](docs/decisiones.md) y [docs/api.md](docs/api.md).
