# PROOFLOOP — Arquitectura

## Capas

1. **Frontend**: interfaz premium responsive, móvil primero, navegación por módulos (Discover, My Journey, Proof Updates, Proof Cards, Challenges, Community, Leaderboard, Creator Hub, Analytics, Admin).
2. **Lógica de negocio (servidor)**: acciones tipadas con validación; la privacidad se filtra en servidor (pruebas privadas, de seguidores u ocultas y comentarios ocultos nunca llegan a quien no debe verlos); escrituras y administración solo para el propietario; invitados con vista pública de solo lectura.
3. **Datos**: base de datos propia de la aplicación con 14 tablas e imágenes de evidencia en almacenamiento propio. Analytics se calcula desde datos reales; sin datos, ceros honestos.

## Tablas (14)

`profiles`, `categories`, `goals`, `proofs`, `comments`, `reactions`, `follows`, `blocks`, `challenges`, `challenge_participants`, `notifications`, `reports`, `invites`, `settings`.

Relaciones principales: un perfil tiene objetivos, pruebas y desafíos; una prueba pertenece a un perfil y una categoría y recibe comentarios y reacciones; los desafíos agrupan participantes con progreso; follows/blocks conectan perfiles; reports alimenta moderación; invites registra invitaciones y canjes reales.

## Seguridad

- Roles usuario/administrador y planes FREE/PRO/BUSINESS en el perfil.
- Privacidad por prueba: pública, seguidores o privada; moderación puede ocultar contenido.
- Bloqueo y denuncia de usuarios/contenido; anti-spam por validación y permisos en servidor.
- Nunca se muestra información privada en vistas públicas.
- Eliminación de cuenta/perfil con todo su contenido desde administración.

## Preparado, no conectado

- **Supabase**: PostgreSQL + RLS + Auth + Storage. Esquema en `supabase/schema.sql`, sin ejecutar. Requiere proyecto y claves del propietario; las claves de servicio nunca van en el frontend.
- **Pagos**: estructura de planes lista, sin pasarela ni transacciones.
- **Hosting público / PWA / SEO indexable**: requiere despliegue fuera del espacio actual; perfiles públicos e invitaciones ya funcionan dentro de la app.
