# ⚽ NorteGol — Gestión Deportiva Institucional

> **Solución móvil y arquitectura de datos para la gestión técnica, estadística y el seguimiento del rendimiento físico en los procesos deportivos universitarios.**
> *Proyecto desarrollado para la Universidad de Pamplona, Sede Villa del Rosario.*

---

## 📌 Descripción del Proyecto

**NorteGol** es una aplicación móvil nativa para Android desarrollada en **Flutter**, diseñada para digitalizar, centralizar y optimizar la gestión de torneos internos de fútbol y el seguimiento biométrico de los deportistas en la Universidad de Pamplona (Sede Villa del Rosario).

### ¿Para qué sirve?

El sistema reemplaza las planillas manuales en papel por una plataforma digital que permite:

* **Gestión Organizativa:** Creación y administración de clubes, equipos, categorías e inscripción de deportistas.
* **Captura de Datos en Campo:** Registro ágil en tiempo real de eventos de partido (goles, asistencias, faltas, tarjetas y minutos jugados).
* **Seguimiento Biométrico y Antropométrico:** Monitoreo histórico de variables físicas (peso, talla e índice de masa corporal) para los atletas universitarios.
* **Consultas y Analítica:** Panel visualizado para la comunidad estudiantil y cuerpo técnico sobre tablas de posiciones, calendarios de partidos e indicadores de rendimiento individual.

---

## 🛠️ Requisitos Previos

Asegúrate de contar con el siguiente entorno de desarrollo configurado:

* **Flutter SDK:** `>= 3.24.0`
* **Dart SDK:** `>= 3.5.0`
* **Android SDK:** API Level 21 (Android 5.0 Lollipop) o superior.
* **Android Studio / VS Code:** Con extensiones oficiales de Flutter y Dart.
* **Gradle:** versión `>= 8.14.0`
* **Android NDK:** versión `27.0.12077973` (o `>= 27.0`)

---

## 🚀 Instalación y Configuración

### 1. Clonar el repositorio

```bash
git clone https://github.com/thisisjoeltorres/NorteGolApp
cd nortegol

```

### 2. Instalar dependencias

```bash
flutter pub get

```

### 3. Configurar variables de entorno (`.env`)

Crea un archivo `.env` en la raíz del proyecto (a la altura de `pubspec.yaml`):

```bash
cp .env.example .env

```

Define las credenciales de **Supabase** dentro de tu archivo `.env`:

```env
# Configuración de Supabase
SUPABASE_URL=https://tu-proyecto.supabase.co
SUPABASE_ANON_KEY=tu_anon_key_de_supabase
SUPABASE_SERVICE_ROLE_KEY=tu_service_role_key_de_supabase

```

> ⚠️ **Importante:** Asegúrate de que el archivo `.env` esté incluido en tu `.gitignore` para no exponer las llaves públicas o privadas del backend.

### 4. Ejecutar la aplicación

Conecta un dispositivo Android en modo depuración USB o inicia un emulador Android y ejecuta:

```bash
flutter run

```

---

## 🗄️ Base de Datos y Schema SQL

El backend utiliza **Supabase** (PostgreSQL) para la persistencia relacional de datos, autenticación de usuarios por roles y gestión de perfiles.

* Puedes revisar la estructura de las tablas, funciones relacionales y políticas de acceso en el archivo SQL:
👉 **[Ver Schema SQL y Migraciones](./database/schema.sql)**

---

## 📁 Estructura del Proyecto

El código está estructurado bajo principios de **Clean Architecture / Feature-First**:

```text
lib/
├── enums/                 # Definición de enumeradores globales (roles, estados de partido, posiciones)
├── l10n/                  # Archivos de localización e internacionalización (.arb)
│   ├── app_en.arb         # Recurso de cadenas en inglés
│   ├── app_es.arb         # Recurso de cadenas en español
│   └── l10n.dart          # Configuración y delegados de traducción
├── views/                 # Capa de presentación (Vistas, componentes y estilos)
│   ├── components/        # Widgets reutilizables (ActionButtons, BottomNavBar, tarjetas, etc.)
│   ├── styles/            # Sistema de diseño (Paleta de colores, espaciados y temas claro/oscuro)
│   ├── utils/             # Lógica de soporte, utilidades y servicios
│   │   ├── services/      # Capa de servicios y comunicación con Backend/Supabase 
│   │   │                  # (auth_service.dart, club_service.dart, player_service.dart, etc.)
│   │   ├── custom-page-router.dart # Gestor de rutas y transiciones personalizadas
│   │   ├── shared_prefs.dart       # Gestión de almacenamiento local persistente
│   │   └── update_observable.dart  # Patrón de reactividad para actualización de vistas
│   ├── about_view.dart    # Vista de información institucional y créditos
│   ├── club_form_view.dart# Formulario de registro y edición de clubes
│   ├── dashboard_view.dart# Panel principal de gestión y analítica
│   └── ...                # Demás pantallas principales de la aplicación
├── l10n.yaml              # Archivo de configuración de código generado para i18n
└── main.dart              # Punto de entrada principal y configuración inicial de la app

```

---

## 🧠 Puntos Clave de la Arquitectura Técnica

* **BaaS & Relaciones:** Integración completa con esquemas relacionales de Supabase para consultas directas y eficientes.
* **UX Centrada en el Campo (UCD):** Interfaces táctiles de alta velocidad optimizadas para el registro ágil de eventos en partidos sin interferir con la fluidez del juego.