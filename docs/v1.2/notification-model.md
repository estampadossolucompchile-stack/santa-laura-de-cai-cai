# Notificaciones v1.2

Diseño pendiente de implementación real. Bandeja por usuario con identificador de evento único, categoría, fecha, lectura y destino interno permitido. Eventos obligatorios: solicitudes, resoluciones, cambios de sesiones y reuniones según rol y ámbito. Opcionales: Vida del Club y actividades sociales. Preferencias opcionales por categoría y canal; push requiere consentimiento del dispositivo. La bandeja obligatoria no depende de push.

Servidor determina destinatarios a partir de roles activos y vínculos verificados; deduplicar por usuario y evento. No incluir nombres de menores ni información pedagógica en push. Validar autorización al abrir el destino. Desvincular suscripciones al cerrar sesión; retirar endpoints caducados. No almacenar contenido privado en caché del service worker.

Pruebas pendientes: aislamiento entre cuentas, revocación de roles, duplicados, preferencias, permiso denegado, dispositivos múltiples, cierre de sesión y entrega real. La demo no implementa estos controles de servidor.

## Preferencias multirrol
Guardar preferencias opcionales por ID de asignación activa, no por etiqueta de rol. Los avisos obligatorios dependen del rol y alcance; el servidor valida destinatarios y deduplica por evento y usuario. El módulo profile-notifications.mjs es catálogo de ejemplo, no entrega ni autorización. Pendiente interfaz y pruebas ejecutadas.
