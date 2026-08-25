# 🚀 Guía de Despliegue y Configuración Inicial - NorteGol

Este documento describe los pasos técnicos necesarios para preparar el entorno de backend en Supabase, crear el primer usuario administrador (Entrenador) y generar el archivo ejecutable (APK) del proyecto NorteGol.

---

## 🗄️ 1. Ejecución de Migraciones SQL en Supabase

El esquema de la base de datos y sus funciones RPC se han estructurado en una serie de migraciones. Para que la aplicación funcione correctamente, deben ejecutarse en orden dentro del **SQL Editor** del panel de Supabase.

### Pasos para la ejecución:
1. Ingresa al dashboard de tu proyecto en Supabase.
2. Dirígete a la sección **SQL Editor** en el menú lateral izquierdo.
3. Abre un **New Query** y ejecuta los scripts en el siguiente orden estricto:

* **01_schema_inicial.sql:** Crea las extensiones (`uuid-ossp`, `pgcrypto`), los tipos ENUM (`rol_usuario`, `posicion_jugador`, etc.) y las tablas principales (`usuarios`, `clubes`, `equipos`, `miembros`, `partidos`, etc.).
* **02_triggers_auth.sql:** Instala la función `fn_sync_nuevo_usuario()` y el trigger `tg_sync_auth_usuario` que sincroniza los registros de `auth.users` hacia `public.usuarios`.
* **03_login_documento.sql:** Agrega la columna `numero_documento` a la tabla usuarios y crea la función RPC `fn_email_por_documento` para permitir el inicio de sesión mediante documento de identidad.
* **04_rpc_crear_usuario.sql:** Implementa la función `fn_crear_usuario_auth` que permite registrar usuarios directamente en `auth.users` utilizando el encriptado correcto (`extensions.crypt` con factor de costo 10, compatible con GoTrue).
* **05_ajustes_partidos.sql:** Modifica la tabla `partidos` permitiendo equipos visitantes externos (`nombre_equipo_visitante`) y registrando la `hora_inicio`.
* **06_politicas_rls.sql:** Habilita el Row Level Security (RLS) y establece las políticas de lectura (`usuarios_ver_propio`) para garantizar la privacidad de los datos.

> ⚠️ **Nota:** Si experimentas problemas de recursión infinita con las políticas de seguridad durante la configuración inicial, puedes deshabilitar temporalmente el RLS en la tabla usuarios con `ALTER TABLE usuarios DISABLE ROW LEVEL SECURITY;`, realizar las pruebas, y volver a habilitarlo.

---

## 👤 2. Creación del Primer Entrenador (Configuración Manual)

Por diseño de seguridad, todos los usuarios nuevos registrados a través del trigger de sincronización reciben el rol de `jugador`. Para acceder a los módulos de gestión deportiva, es necesario promover manualmente a un usuario al rol de `entrenador`.

1. Ve a la sección **Authentication > Users** en Supabase y haz clic en **Add user** -> **Create new user**. 
2. Ingresa un correo electrónico y una contraseña. (El trigger creará la fila correspondiente en `public.usuarios`).
3. Ve al **SQL Editor** y ejecuta la siguiente consulta para promover al usuario y asignarle su número de documento (necesario para hacer login en la app):

```sql
-- Promover a entrenador y asignar documento
UPDATE public.usuarios 
SET rol = 'entrenador', 
    numero_documento = '123456789',
    nombre_completo = 'Nombre Apellido' -- Reemplazar por el documento real
WHERE email = 'correo_del_entrenador@ejemplo.com'; -- Reemplazar por el correo registrado

```

A partir de este momento, puedes iniciar sesión en la aplicación móvil ingresando el número de documento y la contraseña. Este entrenador ya tendrá los permisos necesarios para crear clubes, equipos y registrar jugadores.

---

## 📱 3. Compilación y Generación del APK (Android)

Para generar el instalador de la aplicación para dispositivos Android, asegúrate de tener conectado tu entorno de Flutter y ejecutar los siguientes comandos desde la raíz del proyecto en tu terminal.

### Limpieza e instalación de dependencias:

```bash
flutter clean
flutter pub get

```

### Generación del Release:

```bash
flutter build apk --release

```

> **Nota técnica:** Este proyecto está configurado para requerir **Gradle 8.14.0+** y **Android NDK 27.0+** (específicamente la versión `27.0.12077973`). Si el compilador arroja un error de NDK, asegúrate de que tu archivo `android/app/build.gradle.kts` (o `build.gradle`) tenga especificada la versión: `ndkVersion = "27.0.12077973"`.

### Ubicación del APK:

Una vez finalizado el proceso de compilación, el archivo instalable se encontrará en la siguiente ruta:
`build/app/outputs/flutter-apk/app-release.apk`

Este archivo `.apk` puede ser transferido a cualquier dispositivo Android físico para su instalación y evaluación.