# 📋 Kanban App

Aplicación móvil de gestión de proyectos tipo **Kanban** desarrollada con **Flutter** y **Firebase**. Permite crear tableros, organizar tareas en columnas (Por Hacer, En Progreso, Terminado) y moverlas mediante **drag & drop** con sincronización en **tiempo real**.

---

## 📑 Tabla de Contenidos

- [Características](#-características)
- [Capturas de Pantalla](#-capturas-de-pantalla)
- [Tecnologías Utilizadas](#-tecnologías-utilizadas)
- [Arquitectura del Proyecto](#-arquitectura-del-proyecto)
- [Estructura de Archivos](#-estructura-de-archivos)
- [Modelos de Datos](#-modelos-de-datos)
- [Patrones de Diseño](#-patrones-de-diseño)
- [Requisitos Previos](#-requisitos-previos)
- [Instalación y Configuración](#-instalación-y-configuración)
- [Ejecución](#-ejecución)
- [Configuración de Firebase](#-configuración-de-firebase)
- [Funcionalidades por Fase](#-funcionalidades-por-fase)
- [Autores](#-autores)

---

## ✨ Características

- 🔐 **Autenticación** — Registro e inicio de sesión con Firebase Auth
- 📊 **Tableros personales** — Cada usuario crea y gestiona sus propios tableros
- 📝 **Gestión de tareas** — Crear, editar y eliminar tareas con título y descripción
- 🔀 **Drag & Drop** — Arrastrar tareas entre columnas (Por Hacer → En Progreso → Terminado)
- 🎨 **Columnas con color** — Cada estado tiene un color distintivo (azul, naranja, verde)
- 🔄 **Tiempo real** — Sincronización instantánea con Firestore (los cambios se reflejan en todos los dispositivos)
- 🌙 **Tema claro/oscuro** — Se adapta automáticamente a la preferencia del dispositivo
- ✨ **Animaciones** — Transiciones suaves en pantallas de autenticación
- 📱 **Multiplataforma** — Funciona en Android, iOS y Web

---

## 📸 Capturas de Pantalla

> _Agregar capturas de pantalla de la app aquí_

| Login | Tableros | Tablero Kanban |
|---|---|---|
| _screenshot_ | _screenshot_ | _screenshot_ |

---

## 🛠 Tecnologías Utilizadas

| Tecnología | Versión | Propósito |
|---|---|---|
| **Flutter** | SDK ≥3.11.0 | Framework de UI multiplataforma |
| **Dart** | ≥3.11.0 | Lenguaje de programación |
| **Firebase Core** | ^3.12.1 | Inicialización de Firebase |
| **Firebase Auth** | ^5.5.1 | Autenticación de usuarios |
| **Cloud Firestore** | ^5.6.7 | Base de datos NoSQL en tiempo real |
| **Flutter Riverpod** | ^2.6.1 | Gestión de estado reactivo |
| **Drag and Drop Lists** | ^0.4.1 | Funcionalidad de arrastrar y soltar |
| **Go Router** | ^14.8.1 | Navegación declarativa |

---

## 🏗 Arquitectura del Proyecto

La app sigue una **arquitectura por features** (funcionalidades), donde cada feature tiene sus propias capas:

```
┌──────────────────────────────────────────────┐
│                 PRESENTACIÓN                  │
│         (Screens, Widgets, UI)               │
├──────────────────────────────────────────────┤
│                   LÓGICA                      │
│        (Providers, State Management)         │
├──────────────────────────────────────────────┤
│                   DATOS                       │
│      (Repositories, Models, Firebase)        │
└──────────────────────────────────────────────┘
```

### Capas de la Arquitectura

| Capa | Responsabilidad | Ejemplo |
|---|---|---|
| **Presentación** | Widgets y pantallas que el usuario ve | `LoginScreen`, `BoardScreen`, `TaskCard` |
| **Lógica** | Providers de Riverpod que conectan datos con UI | `authNotifierProvider`, `boardsProvider` |
| **Datos** | Repositorios que hablan con Firebase | `AuthRepository`, `BoardRepository` |
| **Dominio** | Modelos de datos (clases Dart) | `BoardModel`, `TaskModel`, `ColumnModel` |

---

## 📁 Estructura de Archivos

```
kanban_app/
├── lib/
│   ├── main.dart                          # Punto de entrada de la app
│   ├── firebase_options.dart              # Configuración auto-generada de Firebase
│   │
│   ├── core/                              # Componentes compartidos
│   │   └── theme/
│   │       └── app_theme.dart             # Temas claro y oscuro (colores, tipografía)
│   │
│   └── features/                          # Funcionalidades de la app
│       │
│       ├── auth/                          # 🔐 AUTENTICACIÓN
│       │   ├── data/
│       │   │   └── auth_repository.dart   # Operaciones con Firebase Auth
│       │   ├── domain/
│       │   │   └── user_model.dart        # Modelo de usuario
│       │   ├── logic/
│       │   │   └── auth_provider.dart     # Providers de autenticación
│       │   └── presentation/
│       │       ├── login_screen.dart      # Pantalla de inicio de sesión
│       │       └── register_screen.dart   # Pantalla de registro
│       │
│       └── kanban/                        # 📋 TABLERO KANBAN
│           ├── data/
│           │   ├── models/
│           │   │   ├── board_model.dart   # Modelo de tablero
│           │   │   ├── column_model.dart  # Modelo de columna
│           │   │   └── task_model.dart    # Modelo de tarea
│           │   └── task_repository.dart   # Operaciones CRUD con Firestore
│           ├── logic/
│           │   └── board_provider.dart    # Providers del tablero
│           └── presentation/
│               ├── screens/
│               │   ├── board_list_screen.dart  # Lista de tableros del usuario
│               │   └── board_screen.dart       # Tablero individual con Drag & Drop
│               └── widgets/
│                   ├── kanban_column.dart      # Widget de columna
│                   └── task_card.dart          # Widget de tarjeta de tarea
│
├── android/                               # Configuración nativa Android
├── ios/                                   # Configuración nativa iOS
├── web/                                   # Configuración para navegador
├── pubspec.yaml                           # Dependencias del proyecto
└── README.md                              # Este archivo
```

---

## 📦 Modelos de Datos

### Estructura en Firestore

```
Firestore
├── boards/                    # Colección de tableros
│   └── {boardId}
│       ├── title: String
│       ├── ownerId: String    # UID del usuario creador
│       └── createdAt: Timestamp
│
├── columns/                   # Colección de columnas
│   └── {columnId}
│       ├── title: String      # "Por Hacer", "En Progreso", "Terminado"
│       ├── boardId: String    # Referencia al tablero padre
│       └── position: int     # Orden de la columna (0, 1, 2)
│
└── tasks/                     # Colección de tareas
    └── {taskId}
        ├── title: String
        ├── description: String
        ├── boardId: String    # Referencia al tablero
        ├── columnId: String   # Referencia a la columna actual
        ├── position: int      # Orden dentro de la columna
        └── createdAt: Timestamp
```

### Relaciones entre Modelos

```
Usuario (Firebase Auth)
    │
    └── 1:N ── Board (Tablero)
                  │
                  ├── 1:N ── Column (Columna)
                  │             │
                  └── 1:N ── Task (Tarea) ── pertenece a ── Column
```

### Índices de Firestore Requeridos

| Colección | Campo 1 | Campo 2 | Orden |
|---|---|---|---|
| `boards` | `ownerId` (Asc) | `createdAt` (Desc) | Compuesto |
| `columns` | `boardId` (Asc) | `position` (Asc) | Compuesto |
| `tasks` | `boardId` (Asc) | `position` (Asc) | Compuesto |

---

## 🧩 Patrones de Diseño

### 1. Patrón Repository
Encapsula toda la lógica de acceso a datos (Firestore) en clases separadas. La UI nunca habla directamente con Firebase.

```dart
// ❌ Mal: acceder a Firestore desde la UI
FirebaseFirestore.instance.collection('boards').add(...);

// ✅ Bien: usar el repositorio
ref.read(boardRepositoryProvider).createBoard(title: 'Mi tablero', ownerId: uid);
```

### 2. Patrón Provider (Riverpod)
Gestión de estado reactivo. Los providers actúan como intermediarios entre los repositorios y la UI.

```dart
// Provider que emite un Stream de tableros en tiempo real
final boardsProvider = StreamProvider.family<List<BoardModel>, String>((ref, userId) {
  return ref.read(boardRepositoryProvider).watchBoards(userId);
});
```

### 3. Optimistic UI
Al arrastrar una tarea, la UI se actualiza **inmediatamente** (antes de que Firebase responda). Esto hace que la app se sienta instantánea.

```
1. Usuario arrastra tarea ──→ 2. UI se actualiza al instante
                               └──→ 3. Firebase se actualiza en segundo plano
```

### 4. Arquitectura por Features
Cada funcionalidad (auth, kanban) tiene su propia carpeta con capas separadas (data, domain, logic, presentation), facilitando el mantenimiento y escalabilidad.

---

## 📋 Requisitos Previos

Antes de ejecutar el proyecto, asegúrate de tener instalado:

| Herramienta | Versión mínima | Verificar con |
|---|---|---|
| **Flutter SDK** | ≥ 3.11.0 | `flutter --version` |
| **Dart SDK** | ≥ 3.11.0 | `dart --version` |
| **Android Studio** | Última versión | Para emulador Android |
| **Git** | Cualquier versión | `git --version` |
| **Cuenta Firebase** | — | [console.firebase.google.com](https://console.firebase.google.com) |

### Verificar instalación

```bash
flutter doctor
```

---

## 🚀 Instalación y Configuración

### 1. Clonar el repositorio

```bash
git clone <URL_DEL_REPOSITORIO>
cd kanban_app
```

### 2. Instalar dependencias

```bash
flutter pub get
```

### 3. Configurar Firebase

El proyecto ya incluye `firebase_options.dart` con la configuración del proyecto Firebase `kanbanapp-21ee4`. Si deseas usar tu propio proyecto Firebase:

```bash
# Instalar Firebase CLI
npm install -g firebase-tools

# Autenticarte
firebase login

# Instalar FlutterFire CLI
dart pub global activate flutterfire_cli

# Configurar (selecciona tu proyecto)
flutterfire configure
```

### 4. Habilitar Modo Desarrollador (Windows)

Si estás en Windows, necesitas habilitar el Modo Desarrollador para los symlinks:

```powershell
start ms-settings:developers
```

Activa "Modo de desarrollador" en la ventana que se abre.

---

## ▶️ Ejecución

### En navegador (Chrome)

```bash
flutter run -d chrome
```

### En dispositivo Android (USB)

```bash
# Ver dispositivos conectados
flutter devices

# Ejecutar en el dispositivo
flutter run -d <nombre_del_dispositivo>
```

### Generar APK para distribución

```bash
flutter build apk --release
```

El APK se genera en: `build/app/outputs/flutter-apk/app-release.apk`

### Comandos útiles durante desarrollo

| Comando | Acción |
|---|---|
| `r` | Hot Reload (recarga cambios al instante) |
| `R` | Hot Restart (reinicia la app) |
| `q` | Cerrar la app |
| `flutter clean` | Limpiar caché de compilación |
| `flutter pub get` | Reinstalar dependencias |

---

## 🔥 Configuración de Firebase

### Servicios utilizados

| Servicio | Uso |
|---|---|
| **Firebase Authentication** | Registro e inicio de sesión con email/contraseña |
| **Cloud Firestore** | Base de datos NoSQL para tableros, columnas y tareas |

### Reglas de seguridad de Firestore

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Solo usuarios autenticados pueden leer/escribir
    match /boards/{boardId} {
      allow read, write: if request.auth != null
                         && request.auth.uid == resource.data.ownerId;
      allow create: if request.auth != null;
    }

    match /columns/{columnId} {
      allow read, write: if request.auth != null;
    }

    match /tasks/{taskId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

---

## 📌 Funcionalidades por Fase

### Fase 1 — Autenticación ✅
- Registro de usuarios con email y contraseña
- Inicio de sesión
- Cierre de sesión
- Persistencia de sesión (no necesita hacer login cada vez)
- `AuthGate`: redirige automáticamente según el estado de autenticación

### Fase 2 — CRUD del Tablero ✅
- Crear tableros con título personalizado
- Al crear un tablero, se generan automáticamente 3 columnas:
  - **Por Hacer** (posición 0)
  - **En Progreso** (posición 1)
  - **Terminado** (posición 2)
- Agregar tareas a cualquier columna
- Editar título y descripción de tareas
- Eliminar tareas individuales
- Eliminar tableros completos (cascada: elimina columnas y tareas)
- Sincronización en tiempo real con Firestore

### Fase 3 — Drag & Drop ✅
- Arrastrar tareas entre columnas
- Reordenar tareas dentro de la misma columna
- **Optimistic UI**: actualización instantánea de la interfaz
- `WriteBatch`: persistencia atómica de posiciones en Firestore
- Layout vertical de columnas con scroll

### Fase 4 — Pulido Visual ✅
- Tema centralizado con paleta de colores indigo/violeta
- Soporte para tema claro y oscuro (`ThemeMode.system`)
- Animaciones de entrada en pantallas de auth (fade + slide)
- Columnas con colores distintivos:
  - 🔵 **Por Hacer** — Azul
  - 🟠 **En Progreso** — Naranja/Ámbar
  - 🟢 **Terminado** — Verde
- Cards con bordes sutiles y elevación Material 3
- Estado vacío atractivo en la lista de tableros
- Bottom sheet para opciones de tarea
- Diálogos de confirmación para acciones destructivas

---

## 👥 Autores

- **Aaron Duque** — Desarrollo completo

---

## 📄 Licencia

Este proyecto fue desarrollado como parte del curso de **Desarrollo de Software** — 7mo Semestre — Universidad Alejandro de Humboldt (UAH).
