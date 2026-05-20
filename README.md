# MyMoney - App de Finanzas Personales

**MyMoney** es una aplicación móvil que te ayuda a controlar tu dinero de forma sencilla. ¿Cuánto gastaste este mes? ¿Cuánto ganaste? ¿En qué se te va el dinero? Todo eso y más, en un solo lugar.

---

## ¿Qué hace esta app?

Imagina que MyMoney es tu **cuaderno de cuentas digital**. Con ella puedes:

- **Registrar dinero que entra** (tu salario, un regalo, etc.)
- **Registrar dinero que sale** (comida, transporte, entretenimiento)
- **Ver cuánto dinero tienes** disponible (tu saldo)
- **Revisar tu historial** de movimientos
- **Ver gráficas** de cómo gastas tu dinero
- **Organizar tus gastos** por categorías

---

## ¿Cómo funciona? (Explicación simple)

La app tiene 5 pantallas principales accesibles desde el menú inferior:

| Pantalla | ¿Qué hace? |
|----------|------------|
| **Agregar** | Registrar una nueva transacción (ingreso o gasto) |
| **Saldo** | Ver cuánto dinero tienes, cuánto ganaste y cuánto gastaste |
| **Historial** | Ver todas tus transacciones ordenadas por fecha |
| **Estadísticas** | Ver gráficas de tus gastos e ingresos |
| **Categorías** | Crear y organizar categorías para tus transacciones |

---

## Tecnologías que usa este proyecto

Si eres desarrollador y te interesa saber qué hay "por debajo":

| Tecnología | ¿Qué es? | ¿Para qué se usa? |
|------------|----------|-------------------|
| **Flutter** | Framework de Google para crear apps | Construir la interfaz de la aplicación |
| **Dart** | Lenguaje de programación | El código de la app está escrito en Dart |
| **Provider** | Librería de gestión de estado | Comunicar datos entre partes de la app |
| **fl_chart** | Librería para hacer gráficas | Mostrar las estadísticas con gráficos |
| **http** | Librería para hacer peticiones web | Comunicarse con el servidor |

---

## Arquitectura del proyecto

El código está organizado en carpetas para que sea más fácil encontrar cada cosa:

```
lib/
├── main.dart              # Punto de inicio de la app
├── models/
│   └── models.dart        # Definición de datos (Usuario, Transacción, etc.)
├── screens/
│   ├── login_screen.dart       # Pantalla de inicio de sesión
│   ├── registro_screen.dart    # Pantalla de registro
│   ├── home_screen.dart        # Pantalla principal con navegación
│   ├── transaccion_screen.dart # Agregar nuevas transacciones
│   ├── saldo_screen.dart       # Ver saldo actual
│   ├── historial_screen.dart    # Ver historial de movimientos
│   ├── estadisticas_screen.dart# Ver gráficas
│   └── categorias_screen.dart  # Gestionar categorías
└── services/
    ├── api_service.dart        # Comunicación con el servidor
    ├── auth_service.dart       # Manejo de inicio/cierre de sesión
    ├── categoria_service.dart  # Gestión de categorías
    ├── transaccion_service.dart# Gestión de transacciones
    ├── estadistica_service.dart# Obtención de estadísticas
    └── theme_provider.dart     # Cambio entre modo claro/oscuro
```

### Explicación de las carpetas

- **`models/`** - Son como "molde" para los datos. Definen qué forma tienen los datos (un usuario tiene nombre, email, etc.)
- **`screens/`** - Son las pantallas que ve el usuario. Cada archivo es una vista diferente
- **`services/`** - Son servicios que hacen trabajo "detrás de cámaras": conectarse al servidor, guardar datos, etc.

---

## Requisitos para ejecutar

### 1. Tener Flutter instalado
```bash
# Verifica que Flutter esté instalado
flutter --version
```

### 2. Tener un servidor backend
La app se conecta a un servidor API en `http://localhost:5000/api`. Necesitas tener el backend corriendo para que la app funcione.

### 3. Instalar las dependencias
```bash
cd mymoney_app
flutter pub get
```

### 4. Ejecutar la app
```bash
# En un dispositivo físico o emulador
flutter run

# Para ver todos los dispositivos disponibles
flutter devices
```

---

## Configuración importante

### Cambiar la URL del servidor

Si el servidor no está en tu computadora local, necesitas cambiar la URL en:

**Archivo:** `lib/services/api_service.dart`, línea 7

```dart
// Cambia esto:
static const String baseUrl = 'http://localhost:5000/api';

// Por la IP de tu servidor, por ejemplo:
static const String baseUrl = 'http://192.168.1.100:5000/api';
```

### Permisos de red (Android)

Si estás probando en Android y tienes problemas de conexión, verifica que el archivo `android/app/src/main/AndroidManifest.xml` tenga:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

---

## Estructura de datos

### Usuario
```json
{
  "id": 1,
  "nombre": "Juan Pérez",
  "email": "juan@ejemplo.com"
}
```

### Transacción
```json
{
  "id": 1,
  "monto": 150.50,
  "descripcion": "Compra en supermercado",
  "tipo": "gasto",
  "id_categoria": 2,
  "fecha": "2024-01-15"
}
```

### Categoría
```json
{
  "id_categoria": 1,
  "nombre": "Alimentación"
}
```

---

## Modo oscuro

La app soporta modo claro y modo oscuro. Puedes cambiarlo tocando el ícono de sol/luna en la barra superior de la pantalla principal.

---

## Próximos pasos (si quieres mejorar la app)

Aquí hay algunas ideas para continuar el desarrollo:

1. **Notificaciones** - Recordatorios de gastos frecuentes
2. **Presupuestos** - Establecer límites de gasto por categoría
3. **Gráficos más complejos** - Comparar meses, tendencias
4. **Exportar datos** - Descargar tu historial en PDF o Excel
5. **Monedas múltiples** - Soporte para distintas monedas

---

## ¿Encontraste un problema?

Si algo no funciona:

1. Verifica que el servidor backend esté corriendo
2. Verifica que la URL en `api_service.dart` sea correcta
3. Revisa la consola de Flutter para ver mensajes de error
4. Asegúrate de tener todas las dependencias instaladas (`flutter pub get`)

---

## Licencia