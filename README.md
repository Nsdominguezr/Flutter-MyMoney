# MyMoney - App de Finanzas Personales

> La forma más simple de controlar tu dinero.

---

## ¿Qué es MyMoney?

MyMoney es una app que te ayuda a saber:
- **¿Cuánto dinero tienes?**
- **¿Cuánto ganas?**
- **¿Cuánto gastas?**
- **¿En qué gastas más?**

---

## Empezar a usar (5 minutos)

### Paso 1: Descargar e instalar
```bash
flutter pub get
flutter run
```

### Paso 2: Crear una cuenta
1. Abre la app
2. Toca "Regístrate"
3. Ingresa tu nombre, email y contraseña
4. ¡Listo!

### Paso 3: Empezar a registrar
- **Agregar dinero**: Toca "Agregar" y selecciona si es ingreso o gasto
- **Ver saldo**: Toca "Saldo" para ver tu dinero total
- **Ver historial**: Toca "Historial" para ver todas tus transacciones
- **Ver gráficas**: Toca "Estadísticas" para ver cómo gastas
- **Crear categorías**: Toca "Categorías" para organizar tus gastos

---

## Las 5 pantallas explicadas

```
┌─────────────────────────────────────────┐
│           [Barra superior]               │
│    Nombre usuario    MyMoney    🌙 🚪   │
├─────────────────────────────────────────┤
│                                         │
│           [Contenido]                   │
│                                         │
│                                         │
├─────────────────────────────────────────┤
│  Agregar │  Saldo  │ Historial │ Gráf.  │
└─────────────────────────────────────────┘
```

| Icono | Pantalla | ¿Qué hace? |
|-------|----------|-------------|
| ➕ | **Agregar** | Registrar dinero que entra o sale |
| 💰 | **Saldo** | Ver cuánto dinero tienes |
| 📋 | **Historial** | Ver todas tus transacciones |
| 📊 | **Estadísticas** | Ver gráficas de gastos |
| 🏷️ | **Categorías** | Crear grupos para organizar |

---

## Agregar un gasto (paso a paso)

1. Toca **Agregar** (➕)
2. Selecciona **"Gasto"** (rojo)
3. Escribe el **monto** (ej: 15000)
4. (Opcional) Escribe una descripción
5. Selecciona una **categoría**
6. Toca **"Guardar"**

Para agregar un ingreso, es igual pero seleccionas **"Ingreso"** (verde).

---

## Categorías

Las categorías te permiten organizar tus gastos. Ejemplos:

| Categoría | Para qué |
|-----------|----------|
| 🍔 Comida | Restaurantes, mercado, cocina |
| 🚌 Transporte | Buses, taxis, gasolina |
| 🎬 Entretenimiento | Cine, juegos, streaming |
| 💊 Salud | Medicinas, dokter |
| 👕 Ropa | Compras de ropa |
| 📚 Estudios | Libros, cursos, matrícula |

**Crear categoría nueva:**
1. Ve a **Categorías**
2. Escribe el nombre
3. Toca **"Crear"**

---

## Configuración del servidor

La app se conecta a un servidor para guardar tus datos.

**¿Dónde cambiar la dirección del servidor?**
```
Archivo: lib/services/api_service.dart
Línea: 7

Cambia:
  static const String baseUrl = 'http://192.168.1.4:5000/api';

Por la IP de tu servidor.
```

**¿Cómo saber la IP de tu computadora?**
- Windows: `ipconfig` enCMD
- Mac/Linux: `ifconfig` en terminal
- Busca la que diga "IPv4" (ej: 192.168.1.100)

---

## Cambiar entre modo claro y oscuro

Toca el icono 🌙/☀️ en la parte superior derecha de la pantalla principal.

---

## Estructura del proyecto (para desarrolladores)

```
lib/
├── main.dart              # Inicio de la app
├── screens/               # Las 8 pantallas que ves
│   ├── login_screen.dart
│   ├── registro_screen.dart
│   ├── home_screen.dart
│   ├── transaccion_screen.dart
│   ├── saldo_screen.dart
│   ├── historial_screen.dart
│   ├── estadisticas_screen.dart
│   └── categorias_screen.dart
├── services/              # Conexión con el servidor
│   ├── api_service.dart
│   ├── auth_service.dart
│   ├── categoria_service.dart
│   ├── transaccion_service.dart
│   └── estadistica_service.dart
├── models/                # Formato de los datos
│   └── models.dart
├── widgets/               # Componentes reutilizables
│   ├── card_container.dart
│   ├── error_banner.dart
│   ├── loading_button.dart
│   └── confirm_delete_dialog.dart
├── utils/                 # Herramientas útiles
│   ├── currency_helper.dart
│   ├── snackbar_helper.dart
│   └── responsive_helper.dart
└── theme/                 # Colores y temas
    └── app_input_decoration.dart
```

---

## Paleta de colores

```
Fondo principal:     #0d1a0f (verde muy oscuro)
Surface (cards):     #122016 (verde oscuro)
Surface hover:       #1a2e1c (verde oscuro claro)
Texto principal:     #e0f0e1 (verde claro)
Texto secundario:    #7ab87e (verde medio)
Bordes:              #3a5e3e (verde oscuro)
Acento (guardar):    #2e7d32 (verde brillante)
Gastos:              #ff6b6b (rojo)
Ingresos:            #2e7d32 (verde)
```

---

## ¿Problemas comunes?

| Problema | Solución |
|----------|----------|
| "No puedo iniciar sesión" | Verifica tu conexión a internet |
| "No se guardan los datos" | Verifica que el servidor esté corriendo |
| "La app está lenta" | Cierra otras apps y reinicia |
| "No veo las gráficas" | Agrega al menos 1 transacción |

---

## ¿Encontraste un error?

1. Cierra y abre la app
2. Verifica tu conexión a internet
3. Revisa que el servidor esté corriendo
4. Si el problema sigue, reinstala la app

---

## Permisos necesarios (Android)

El archivo `AndroidManifest.xml` debe tener:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

Esto permite que la app se conecte a internet.

---

*¿Preguntas? Revisa este archivo o pregunta a quien desarrolló la app.*