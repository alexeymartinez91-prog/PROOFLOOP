# PROOFLOOP — Entrega final (23 dic 2026)

1. **URL**: la app vive en el espacio PROOFLOOP de Muse (sin enlace público). No hay URL pública desplegada todavía.
2. **Repositorio**: `alexeymartinez91-prog/PROOFLOOP` — este paquete (README, docs/, supabase/, .env.example). El código ejecutable de la app vive en su espacio; este repo es el paquete de producción y referencia.
3. **Arquitectura**: ver `docs/ARCHITECTURE.md`.
4. **Base de datos**: 14 tablas propias (profiles, categories, goals, proofs, comments, reactions, follows, blocks, challenges, challenge_participants, notifications, reports, invites, settings). Arranca vacía salvo el perfil del propietario editable y 8 categorías.
5. **Operativo**: Discover con búsqueda/categorías/tendencias; My Journey con objetivos, historial, racha y logros; Proof Updates con imagen, privacidad, editar/eliminar; Proof Cards PNG descargables (4:5, 9:16, cuadrada); Challenges 7/30/90 con participación, progreso y finalización; Community completa; Leaderboard por constancia con filtros; Creator Hub; Analytics real; Admin Control Center.
6. **Pruebas**: auditoría final en verde en escritorio y móvil, sin errores de consola ni desbordamiento horizontal; acciones verificadas en sandbox (crear prueba, desafío de 30 días, perfil, seguir, comentar, invitación) y en interfaz (publicar Proof Update, abrir detalle, generar Proof Card con descarga PNG). Los datos de prueba viven solo en el sandbox de auditoría.
7. **Pendiente**: Supabase/Auth/Storage sin conectar; registro público email/contraseña; pagos sin pasarela; hosting público/PWA/SEO.
8. **Credenciales a configurar por el propietario**: proyecto Supabase propio (URL + claves) y, cuando se active, pasarela de pagos. Nunca pegar claves secretas en el frontend ni en este repo.
9. **Administración**: ver `docs/ADMIN.md`.
10. **Costes**: actual 0 €. Futuros posibles: Supabase/hosting si se supera el plan gratuito y comisiones de pasarela si se activan pagos.
