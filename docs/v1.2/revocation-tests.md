# Casos negativos pendientes de ejecución

1. Aprobar y vincular apoderado ficticio; revocar como administrador; comprobar que portal queda oculto y requiere nueva solicitud y verificación.
2. Intentar guardar con una decisión sin seleccionar: no emitir respaldo.
3. Seleccionar No en captura institucional y Sí en web: rechazar.
4. Seleccionar No en todos los permisos: registrar decisiones sin inferir autorización.
5. En backend real, revocar acceso sin eliminar historial de auditoría; comprobar bloqueo directo por API y ausencia de envíos posteriores no autorizados.

La demo limpia la vista del historial al revocar; no representa borrado de registros persistentes. No se han ejecutado pruebas de navegador ni de backend.
