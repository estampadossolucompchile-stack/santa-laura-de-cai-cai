# Pruebas móviles v1.2

Entorno: exclusivamente preview de la rama feature/santa-laura-v1.2. No usar datos reales. No confundir éxito de despliegue con aprobación funcional.

| Caso | Acción | Resultado esperado |
|---|---|---|
| NAV-01 | Inicio > Talleres > Infantil > Demostración | Navegación sin errores |
| ROLE-01 | Solicitar acceso como usuario | Pendiente y aviso |
| ROLE-02 | Cambiar a apoderado antes de aprobación | Sin ficha de menor |
| ROLE-03 | Administrador aprueba sin verificar vínculo | Ficha sigue oculta |
| ROLE-04 | Verificar vínculo y cambiar a apoderado | Ficha ficticia visible |
| CONS-01 | Autorizar web sin captura institucional | Rechazo de decisión incoherente |
| CONS-02 | Autorizar captura y web | Confirmación simulada |
| NOT-01 | Desactivar opcionales y simular avisos | Solo obligatorio |
| NOT-02 | Activar Vida del Club y simular avisos | Obligatorio y publicación |
| NOT-03 | Marcar leídas | Contador cero |
| RESET-01 | Recargar | Estado inicial, sin persistencia |

Registrar dispositivo, navegador, URL preview, SHA, fecha, resultado y evidencia por caso. Todos los casos pendientes de ejecución en navegador. La demo no prueba autenticación, RLS, persistencia, entrega push ni consentimiento legal. No publicar en main ni usar menores reales.
