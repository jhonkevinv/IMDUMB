# IMDUMB - Aplicación de Películas

Aplicación Flutter desarrollada como prueba técnica que muestra categorías de películas y el detalle de cada película, implementando Clean Architecture, BLoC para manejo de estado, y consumo de APIs REST.

## 📋 Resumen del Proyecto

- Visualizar categorías de películas obtenidas desde una API REST (The Movie Database)
- Explorar películas por categoría con listas anidadas optimizadas
- Ver detalles completos de películas con carrusel de imágenes, descripción HTML y lista de actores
- Recomendar películas con comentarios personalizados
- Configuración dinámica desde Firebase Realtime Database

## 🏗️ Arquitectura

El proyecto implementa **Clean Architecture** con separación clara de capas:

```
lib/
├── core/                    # Configuración y utilidades compartidas
│   ├── config/              # Configuración de app, Firebase, environments
│   ├── di/                  # Dependency Injection (GetIt)
│   ├── error/               # Manejo de errores
│   └── utils/               # Constantes y utilidades
│
└── features/
    └── movies/              # Feature de películas
        ├── data/            # Capa de datos
        │   ├── datasources/ # Fuentes de datos (API, Cache)
        │   ├── models/      # Modelos de datos (DTOs)
        │   └── repositories/ # Implementación de repositorios
        │
        ├── domain/          # Capa de dominio (lógica de negocio)
        │   ├── entities/    # Entidades de negocio
        │   ├── repositories/ # Interfaces de repositorios
        │   └── usecases/    # Casos de uso
        │
        └── presentation/    # Capa de presentación
            ├── bloc/        # BLoC para manejo de estado
            ├── pages/       # Pantallas
            └── widgets/     # Widgets reutilizables
```

### Flujo de Datos

```
UI (Widgets) 
  → BLoC (Events) 
  → Use Cases 
  → Repository (Interface) 
  → Repository Implementation 
  → Data Source (API/Cache) 
  → Response → Entities → UI (State)
```

## 🛠️ Tech Stack y Dependencias

### Versión de Flutter
- **Flutter SDK**: ^3.9.2
- **Dart SDK**: ^3.9.2

### Dependencias Principales

| Paquete | Versión | Propósito |
|---------|---------|-----------|
| `dio` | ^5.9.0 | Cliente HTTP para consumo de APIs REST |
| `flutter_bloc` | ^9.1.1 | Manejo de estado con BLoC pattern |
| `equatable` | ^2.0.8 | Comparación de objetos para BLoC |
| `firebase_core` | ^4.3.0 | Core de Firebase |
| `firebase_analytics` | ^12.1.0 | Analytics de Firebase |
| `firebase_database` | ^12.1.1 | Realtime Database de Firebase |
| `shared_preferences` | ^2.5.4 | Almacenamiento local simple |
| `get_it` | ^9.2.0 | Dependency Injection |
| `dartz` | ^0.10.1 | Programación funcional (Either) |
| `flutter_html` | ^3.0.0 | Renderizado de HTML |

## 🚀 Cómo Ejecutar el Proyecto

### Prerrequisitos

1. Flutter SDK instalado (versión 3.9.2 o superior)
2. Android Studio / Xcode para desarrollo móvil
3. Cuenta de Firebase configurada
4. API Key de The Movie Database (TMDB)

### Pasos de Instalación

1. **Clonar el repositorio**
   ```bash
   git clone <url-del-repositorio>
   cd IMDUMB
   ```

2. **Instalar dependencias**
   ```bash
   flutter pub get
   ```

3. **Configurar Firebase**
   
   - Crear un proyecto en [Firebase Console](https://console.firebase.google.com/)
   - Habilitar Realtime Database
   - Descargar `google-services.json` (Android) y `GoogleService-Info.plist` (iOS)
   - Colocar los archivos en:
     - Android: `android/app/google-services.json`
     - iOS: `ios/Runner/GoogleService-Info.plist`
   
   - Configurar la estructura en Realtime Database:
     ```json
     {
       "app_config": {
         "app_title": "IMDUMB",
         "initial_message": "Bienvenido a IMDUMB",
         "enable_recommendations": true
       }
     }
     ```

4. **Configurar API Key de TMDB**
   
   - Obtener una API Key gratuita en [TMDB](https://www.themoviedb.org/settings/api)
   - Editar `lib/core/utils/constants.dart` y reemplazar:
     ```dart
     static const String apiKey = 'tu_api_key_aqui';
     ```

5. **Ejecutar la aplicación**
   ```bash
   flutter run
   ```

### Configuración de Environments

El proyecto soporta diferentes environments (dev/prod). Para cambiar el environment, editar `lib/main.dart`:

```dart
// Para desarrollo
final config = AppConfig.dev;

// Para producción
final config = AppConfig.prod;
```

## 🌐 Endpoints Utilizados

La aplicación consume la API de **The Movie Database (TMDB)**:

- **Base URL**: `https://api.themoviedb.org/3`
- **Endpoints**:
  - `GET /genre/movie/list` - Obtener categorías (géneros)
  - `GET /discover/movie?with_genres={id}` - Obtener películas por categoría
  - `GET /movie/{id}?append_to_response=credits,images` - Obtener detalle de película



## 📐 Principios SOLID Documentados

El código documenta la aplicación de los principios SOLID en los siguientes archivos:

### 1. Single Responsibility Principle (SRP)
**Ubicación**: `lib/core/config/app_config.dart`
- La clase `AppConfig` tiene una única responsabilidad: gestionar la configuración de la aplicación.

**Ubicación**: `lib/features/movies/domain/usecases/get_categories.dart`
- Cada Use Case tiene una única responsabilidad: ejecutar una acción de negocio específica.

**Ubicación**: `lib/features/movies/presentation/bloc/movies_bloc.dart`
- El BLoC se encarga únicamente de gestionar el estado relacionado con películas.

**Ubicación**: `lib/features/movies/presentation/widgets/category_section.dart`
- El widget tiene una única responsabilidad: mostrar una categoría y sus películas.

### 2. Open/Closed Principle (OCP)
**Ubicación**: `lib/features/movies/data/repositories/movie_repository_impl.dart`
- La implementación del repositorio está abierta para extensión (puede agregarse cache, offline, etc.) pero cerrada para modificación de la lógica existente.

### 3. Liskov Substitution Principle (LSP)
**Ubicación**: `lib/features/movies/data/models/`
- Los modelos (CategoryModel, MovieModel, MovieDetailModel) extienden las entidades del dominio y pueden ser usados en su lugar sin romper la funcionalidad.

### 4. Interface Segregation Principle (ISP)
**Ubicación**: `lib/features/movies/data/datasources/movie_remote_datasource.dart`
- La interfaz `MovieRemoteDataSource` define solo los métodos necesarios para obtener datos remotos, sin incluir métodos de cache u otras responsabilidades.

### 5. Dependency Inversion Principle (DIP)
**Ubicación**: `lib/core/di/injection_container.dart`
- Las dependencias se inyectan a través de interfaces (abstracciones), no de implementaciones concretas.

**Ubicación**: `lib/features/movies/domain/repositories/movie_repository.dart`
- La capa de dominio define la abstracción (interfaz) y la capa de datos la implementa. Esto permite invertir la dependencia: domain no depende de data, sino al revés.


### Developer:
**Desarrollado por Jhon Vilchez**
