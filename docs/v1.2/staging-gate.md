# Puerta de integración

Antes de activar autenticación y datos reales, disponer de proyecto Supabase de pruebas independiente y configuración de preview separada de producción. Aplicar migraciones revisadas únicamente allí; probar con dos apoderados ficticios, dos menores y un administrador. Verificar RLS por API, aprobación y revocación, persistencia, aislamiento de cuentas, y rollback. Configurar OAuth de preview con redirecciones autorizadas y correo sandbox. No usar credenciales ni datos reales. La demo actual no prueba estos controles. No aplicar SQL de borrador a producción.
