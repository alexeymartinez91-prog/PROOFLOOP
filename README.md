# PROOFLOOP

**LESS PROMISES. MORE PROOF.**

PROOFLOOP es una plataforma social internacional independiente donde las personas documentan objetivos, muestran avances reales, crean trayectorias públicas, participan en desafíos y construyen reputación mediante su progreso.

No es una copia de Instagram, Strava o Habitica, ni una app convencional de seguimiento deportivo.

## Estado (23 dic 2026)

- Aplicación construida y operativa en el espacio PROOFLOOP de Muse (fullstack, datos persistentes propios).
- Este repositorio contiene el paquete de producción: arquitectura, esquema Supabase/PostgreSQL preparado, guía de administración e informe de entrega.
- Coste actual: **0 €**. Sin pagos reales, sin estadísticas inventadas, sin usuarios ficticios.
- Pendiente de credenciales del propietario: Supabase (Auth/PostgreSQL/RLS/Storage), registro público con email/contraseña, pasarela de pagos y hosting público/PWA/SEO indexable. Nada de eso está simulado: en la app aparece marcado como «sin conectar» (Admin → Sistema e integraciones).

## Módulos operativos

Discover · My Journey · Proof Updates · Proof Cards (PNG 4:5, 9:16 y cuadrada) · Challenges 7/30/90 días · Community (seguir, comentarios, reacciones, notificaciones, bloquear, denunciar, invitaciones) · Leaderboard por constancia · Creator Hub · Analytics desde datos reales · Admin Control Center.

## Diseño

Negro `#080808` · Blanco `#FFFFFF` · Gris `#777777` · Plata `#C0C0C0`. Minimalismo editorial, móvil primero, modo oscuro predominante.

## Planes preparados (sin cobro activo)

FREE (comunidad) · PRO (estadísticas avanzadas y creadores) · BUSINESS (comunidades, marcas y organizadores de desafíos).

## Documentación

- `docs/ARCHITECTURE.md` — arquitectura y modelo de datos (14 tablas).
- `docs/DELIVERY.md` — entrega final: pruebas, pendientes, costes.
- `docs/ADMIN.md` — instrucciones de administración.
- `supabase/schema.sql` — esquema PostgreSQL + RLS preparado (no ejecutado).
- `.env.example` — variables necesarias, sin valores reales.

Proyecto completamente independiente: no comparte datos, tablas ni configuración con DARK MUSCLE, ON TRAINING ni ningún otro proyecto.
