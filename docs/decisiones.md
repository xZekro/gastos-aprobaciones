# Decisiones de diseño

- **Dinero**: enteros CLP (`bigint`), nunca float.
- **Reglas en base de datos**: se evalúan con una función pura (`ApprovalRules::Match`): por prioridad, monto mínimo inclusivo y máximo exclusivo. Al enviar, se guarda una copia (`rule_snapshot`) para que cambiar una regla no altere gastos ya enviados.
- **Máquina de estados a mano** (`Expense::TRANSITIONS`), sin gema: son 5 estados y se prueba la matriz completa estado × evento.
- **Lógica en el servidor**: el front solo muestra botones según `can` que entrega la API; la API vuelve a validar todo.
- **Sin autoaprobación**: nadie decide su propio gasto, ni siquiera finanzas (otra persona de finanzas debe hacerlo). `admin` puede cubrir pasos de finanzas.
- **Concurrencia**: bloqueo de fila + `lock_version`; si dos personas deciden a la vez, la segunda recibe 409.
- **Auditoría append-only**: `audit_events` no permite update ni delete; el historial se arma desde ahí (la columna es `data`, porque `changes` choca con ActiveRecord).
- **Una compra, un gasto vivo**: índice único parcial; un gasto rechazado libera la compra.
- **Regla `min < max`** como CHECK en la base.
- **BFF**: cookie `httpOnly` en SvelteKit; el token de Rails nunca llega al navegador, por eso no hay CORS.
- **Rate limit** de login: 10 intentos / 3 min.
- **Demo**: `DEMO_MODE` habilita simular compras; apagado en producción por defecto.
