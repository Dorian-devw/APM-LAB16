# CineKeep - Gestor de Películas (Watchlist) 🎬

CineKeep es una aplicación móvil desarrollada en **Flutter** que permite gestionar una lista de películas por ver y vistas (Watchlist). Cuenta con un backend local desarrollado en **Node.js (Express)** que utiliza un archivo JSON como base de datos y se integra con la API externa de **OMDb** para buscar películas de forma automatizada y autocompletar la información.

---

## 🚀 Requisitos Previos

Antes de comenzar, asegúrate de tener instalado en tu equipo:

* [Flutter SDK](https://docs.flutter.dev/get-started/install) (versión estable).
* [Node.js](https://nodejs.org/) (versión 16 o superior) y npm.
* Un dispositivo físico Android/iOS en modo depuración (conectado a la misma red Wi-Fi que la PC) o un Emulador.

---

## 📦 Clonación e Instalación

### 1. Clonar el repositorio

```bash
git clone <URL_DEL_REPOSITORIO>
cd apm-lab16
```

### 2. Configurar el Servidor (Backend)

1. Navega al directorio del servidor:
   ```bash
   cd server
   ```
2. Instala las dependencias necesarias:
   ```bash
   npm install
   ```

### 3. Configurar la Aplicación (Frontend)

1. Navega al directorio del cliente:
   ```bash
   cd ../cinekeep
   ```
2. Descarga los paquetes y dependencias de Flutter:
   ```bash
   flutter pub get
   ```

---

## ⚙️ Configuración de la Dirección IP (Muy Importante)

Para que el dispositivo móvil o emulador se comunique correctamente con el servidor local:

1. Abre el archivo [api_service.dart](file:///c:/Users/ACER/Desktop/apm-lab16/cinekeep/lib/services/api_service.dart).
2. Localiza la variable estática `localPcIp`:
   ```dart
   static const String localPcIp = '10.88.222.240';
   ```
3. Reemplázala por la **dirección IP local actual** de tu computadora (puedes obtenerla ejecutando `ipconfig` en Windows o `ifconfig` en macOS/Linux). Ambos dispositivos (PC y móvil) deben estar conectados a la misma red Wi-Fi.

---

## ▶️ Ejecución del Proyecto

Para ejecutar todo el laboratorio, sigue estos pasos:

### Paso 1: Iniciar el Servidor API

En una terminal en la carpeta `server/`, ejecuta:

```bash
node index.js
```

El servidor se iniciará en `http://localhost:3000` (escuchando en `0.0.0.0` para admitir peticiones de otros dispositivos).

### Paso 2: Iniciar la Aplicación Flutter

En otra terminal en la carpeta `cinekeep/`, ejecuta:

```bash
flutter run
```

Selecciona tu emulador o dispositivo físico conectado.

---

## 🖼️ Vistas de la Aplicación y Flujo de Trabajo

A continuación se detallan las interfaces de CineKeep utilizando las capturas correspondientes de la carpeta [cinekeep/public](file:///c:/Users/ACER/Desktop/apm-lab16/cinekeep/public):

### 1. Pantalla Principal (Watchlist Completa)

Muestra el listado total de películas guardadas en la base de datos local con su respectiva calificación, director e imagen de póster.
![Watchlist Completa](cinekeep/public/VistaHomeTodas.jpeg)

---

### 2. Filtro: Películas "Por Ver"

Filtra la lista principal mostrando únicamente las películas pendientes de visualización (`watched: false`).
![Películas Por Ver](cinekeep/public/VistaPorVer.jpeg) 

---

### 3. Filtro: Películas "Ya Vistas"

Filtra y muestra únicamente aquellas películas que el usuario ya ha marcado como vistas (`watched: true`).
![Películas Ya Vistas](cinekeep/public/VistaPeliculasYaVistas.jpeg)

---

### 4. Búsqueda y Adición de Películas

La aplicación permite añadir películas de manera manual o buscar a través del servicio integrado de OMDb:

* **Ingresando el término de búsqueda:**
  ![Ingresando Búsqueda](cinekeep/public/VistaBusquedaNombreColocado.jpeg)
* **Resultados de búsqueda desde la API de OMDb:**
  ![Resultados de OMDb](cinekeep/public/VistaBusquedaResultados.jpeg)
* **Autocompletado automático al seleccionar una película:**
  Al seleccionar una película de los resultados de búsqueda, los campos de título, director, año y póster se completan automáticamente para facilitar el guardado en la base de datos local.
  ![Formulario Autocompletado](cinekeep/public/VistaBusquedaNombreAutomatizado.jpeg)
* **Película guardada y visualizada en el Home:**
  ![Película Agregada](cinekeep/public/VistaHomePeliculaBusquedaAgregada.jpeg)

---

### 5. Detalle de una Película

Muestra la información detallada de la película seleccionada, incluyendo la crítica del usuario y su calificación de estrellas.
![Detalle de Película](cinekeep/public/VistaPeliculaDetalle.jpeg)

---

### 6. Edición de Película

Permite modificar los detalles guardados de una película (como la crítica personal, el puntaje o si ya ha sido vista) a través de un formulario interactivo.
![Editar Película](cinekeep/public/VistaPeliculaDetalleEditar.jpeg)

---

### 7. Eliminación de Película

Permite eliminar de forma permanente la película de la lista personal del usuario a través de una acción de confirmación interactiva.
![Eliminar Película](cinekeep/public/VistaPeliculaDetalleEliminar.jpeg)

---

## 🛠️ Tecnologías Utilizadas

* **Frontend**: Flutter (Dart), State Management con Provider, HTTP Client.
* **Backend**: Node.js, Express.js, Morgan (Logger), CORS.
* **Base de Datos**: Archivo JSON local (`database.json`) gestionado mediante el módulo `fs` de Node.
* **API Externa**: OMDb API (Open Movie Database) para búsqueda y obtención de metadatos de películas.
