# API

Autenticación: `Authorization: Bearer <token>` (se obtiene en `POST /api/session`).
Errores: `{ "error": { "code", "message", "details" } }` con 401, 403, 404, 409 (`stale`, `invalid_transition`) y 422 (validación, `comment_required`).

| Método | Ruta | Descripción |
|---|---|---|
| POST / DELETE | `/api/session` | Ingresar / salir |
| GET | `/api/me` | Usuario actual |
| GET | `/api/cards` | Mis tarjetas |
| GET | `/api/card_transactions` | Compras (`?unreported=1`) |
| POST | `/api/card_transactions/simulate` | Solo modo demo |
| GET / POST | `/api/expenses` | Listar / crear rendición |
| GET | `/api/expenses/:id` | Detalle con pasos, historial y `can` |
| POST | `/api/expenses/:id/submit` | Enviar a aprobación |
| POST | `/api/expenses/:id/{approve,reject,request_info}` | Requiere `lock_version`; `comment` obligatorio en reject y request_info |
| GET | `/api/approvals/inbox` | Gastos esperando mi decisión |
