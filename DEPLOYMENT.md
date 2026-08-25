# 🚀 Guía de Despliegue y Configuración Inicial — NorteGol

Este documento describe los pasos técnicos para configurar el backend en Supabase, aplicar la estructura de la base de datos, crear el primer usuario administrador (Entrenador) y compilar la aplicación móvil en Flutter.

---

## 🔑 1. Configuración de Variables de Entorno

Antes de ejecutar o compilar la aplicación, debes configurar las credenciales de conexión al backend en Supabase:

1. Ubícate en la raíz del proyecto.
2. Copia o renombra el archivo de plantilla `.env.example` a `.env`:
   ```bash
   cp .env.example .env
    ```

3. Completa los valores de las variables con las llaves entregadas en el paquete adjunto:
```env
SUPABASE_URL=tu_supabase_url
SUPABASE_ANON_KEY=tu_supabase_anon_key
SUPABASE_SERVICE_ROLE_KEY=tu_service_role_key
```

---

## 🗄️ 2. Ejecución del Esquema de Base de Datos en Supabase

Si estás desplegando una nueva instancia de Supabase, debes migrar las tablas, funciones RPC y restricciones contenidas en la carpeta `database/`.

### Pasos para la ejecución:

1. Ingresa al dashboard de tu proyecto en **Supabase**.
2. Dirígete a la sección **SQL Editor** en el menú lateral.
3. Abre un **New Query**, copia todo el contenido del archivo `database/schema.sql` (o ejecuta las migraciones de la carpeta en orden numérico) y presiona **Run**.

Este script creará:

* Extensiones (`uuid-ossp`, `pgcrypto`) y tipos `ENUM`.
* Tablas del sistema (`usuarios`, `clubes`, `equipos`, `miembros`, `partidos`, `alineaciones`, `eventos_partido`).
* Triggers de sincronización automática entre `auth.users` y `public.usuarios`.
* Funciones RPC (`fn_email_por_documento`, `fn_crear_usuario_auth`).
* Políticas de seguridad Row Level Security (RLS).

> ⚠️ **Nota:** Si experimentas problemas de recursión o bloqueo durante pruebas locales, puedes deshabilitar temporalmente el RLS en la tabla usuarios mediante `ALTER TABLE usuarios DISABLE ROW LEVEL SECURITY;`.

---

## 👤 3. Creación del Primer Entrenador (Configuración Manual)

Por seguridad, todo usuario registrado inicialmente obtiene el rol `jugador`. Para acceder a los módulos administrativos y de gestión técnica de NorteGol, se debe promover el primer usuario a `entrenador`.

1. En el dashboard de Supabase, ve a **Authentication > Users** y haz clic en **Add user** -> **Create new user**.
2. Registra el correo y contraseña del usuario inicial.
3. Dirígete al **SQL Editor** y ejecuta la siguiente consulta para asignarle perfil y documento de acceso:

```sql
UPDATE public.usuarios 
SET rol = 'entrenador', 
    numero_documento = '123456789',
    nombre_completo = 'Nombre del Entrenador'
WHERE email = 'documento@nortegol.com';

```

Con estas credenciales (número de documento y contraseña), el entrenador podrá iniciar sesión en la app y comenzar a crear clubes, plantillas y partidos.

---

## 📱 4. Compilación y Generación del APK (Android)

Asegúrate de tener Flutter configurado correctamente en tu sistema antes de generar el instalador final.

### Limpieza e instalación de dependencias:

```bash
flutter clean
flutter pub get

```

### Compilación del Release (Obfuscado con variables):

Para compilar la versión final de producción ocultando símbolos de depuración y pasando las credenciales por línea de comandos:

```bash
flutter build apk \
  --release \
  --obfuscate \
  --split-debug-info=./debug_info \
  --dart-define=SUPABASE_URL="[https://tu-proyecto.supabase.co](https://tu-proyecto.supabase.co)" \
  --dart-define=SUPABASE_ANON_KEY="tu_anon_key_aqui"
   --dart-define=SUPABASE_SERVICE_ROLE_KEY="tu_service_role_key_aqui"

```

> **Requisitos del entorno:** Este proyecto requiere **Gradle 8.14.0+** y **Android NDK 27.0+** (`ndkVersion = "27.0.12077973"` en `android/app/build.gradle.kts`).

### Ubicación del archivo ejecutable:

El APK generado se encontrará listo para su distribución e instalación en:
`build/app/outputs/flutter-apk/app-release.apk`
