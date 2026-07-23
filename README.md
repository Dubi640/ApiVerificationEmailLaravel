# Laravel Email Verification API

API REST para la verificación de correos electrónicos mediante un código de un solo uso de 6 dígitos. Este proyecto se ejecuta de forma nativa en PHP (usando SQLite como base de datos local) e incluye un programador de tareas (cronjob) automático para el mantenimiento y limpieza de códigos obsoletos.

---

## Requisitos Previos

Asegúrate de tener instalados los siguientes componentes en tu sistema:
- [PHP](https://www.php.net/) 8.2 o superior (con extensiones `pdo_sqlite`, `bcmath`, `curl`, `mbstring`, `xml`)
- [Composer](https://getcomposer.org/) (gestor de dependencias de PHP)

---

## Instalación y Arranque Rápido

### 1. Instalar dependencias
```bash
composer install
```

### 2. Configurar Entorno y Clave de Aplicación
```bash
# Copiar .env.example si no existe tu archivo .env
cp .env.example .env

# Generar la clave de la aplicación
php artisan key:generate
```

### 3. Base de Datos y Migraciones
Asegúrate de que la base de datos SQLite exista e inicia las migraciones:
```bash
# En Windows (PowerShell) o Bash, si el archivo database.sqlite no existe:
# New-Item -ItemType File -Path database/database.sqlite  (PowerShell)
# touch database/database.sqlite (Bash)

php artisan migrate
```

### 4. Iniciar el Servidor Local
```bash
php artisan serve
```

Una vez que termine, la API estará activa y escuchando en **`http://localhost:8000`**.

---

## Script Local Auxiliar (`task` / `task.ps1`)

Hemos incluido scripts auxiliares para ejecutar comandos de Artisan de forma abreviada:

- **En Bash (Linux/Mac/Git Bash):** `./task {serve|test|migrate|schedule|clean-db}`
- **En Windows PowerShell:** `.\task.ps1 {serve|test|migrate|schedule|clean-db}`
- **Con Taskrunner (opcional):** `task {serve|test|migrate|schedule|clean-db}`

---

## Configuración del Envío de Correos (Gmail)

Por defecto, la API escribe todos los correos simulados en el archivo de registros local `storage/logs/laravel.log` (`MAIL_MAILER=log`). 

Si deseas configurar el envío de correos electrónicos reales mediante **Gmail**, sigue estos pasos:

1. **Activar Verificación en dos pasos:**
   Ve a la sección de Seguridad de tu Cuenta de Google y asegúrate de tener activada la *Verificación en dos pasos*.

2. **Generar una Contraseña de Aplicación:**
   - En el buscador de tu Cuenta de Google escribe "Contraseñas de aplicación" (App Passwords) o accede mediante [este enlace](https://myaccount.google.com/apppasswords).
   - Crea una nueva contraseña de aplicación dándole un nombre descriptivo (por ejemplo: `Laravel Verification API`).
   - Copia el código de 16 caracteres generado por Google.

3. **Configurar el archivo `.env`:**
   Abre el archivo `.env` en la raíz del proyecto y edita las siguientes líneas:

   ```env
   MAIL_MAILER=smtp
   MAIL_HOST=smtp.gmail.com
   MAIL_PORT=587
   MAIL_USERNAME=tu-correo-remitente@gmail.com
   MAIL_PASSWORD=los_16_caracteres_de_google_sin_espacios
   MAIL_ENCRYPTION=tls
   MAIL_FROM_ADDRESS="tu-correo-remitente@gmail.com"
   MAIL_FROM_NAME="Laravel API Verification"
   ```

---

## Endpoints de la API

La aplicación expone dos endpoints bajo el prefijo `/api/verification`:

### 1. Solicitar Código de Verificación
Genera un código aleatorio de 6 dígitos, guarda el registro en la base de datos y envía el correo con una plantilla HTML personalizada.

- **URL:** `POST http://localhost:8000/api/verification/request`
- **Headers:** `Accept: application/json`, `Content-Type: application/json`
- **Body (JSON):**
  ```json
  {
    "email": "usuario@ejemplo.com"
  }
  ```
- **Respuesta (200 OK):**
  ```json
  {
    "success": true,
    "message": "Código de verificación enviado con éxito al correo proporcionado."
  }
  ```

### 2. Validar Código de Verificación
Valida si el código introducido coincide con el correo, no ha sido verificado anteriormente y fue creado hace menos de 30 minutos.

- **URL:** `POST http://localhost:8000/api/verification/verify`
- **Headers:** `Accept: application/json`, `Content-Type: application/json`
- **Body (JSON):**
  ```json
  {
    "email": "usuario@ejemplo.com",
    "code": "123456"
  }
  ```
- **Respuesta Exitosa (200 OK):**
  ```json
  {
    "success": true,
    "message": "El correo electrónico ha sido verificado con éxito."
  }
  ```
- **Respuesta de Error / Expirado (400 Bad Request):**
  ```json
  {
    "success": false,
    "message": "El código de verificación es inválido o ha expirado."
  }
  ```

---

## Programador de Tareas (Cronjob)

Se implementó un programador que ejecuta la limpieza de la tabla de verificación cada 30 minutos:
- Elimina los registros que **ya han sido validados** (`is_verified = true`).
- Elimina los registros creados **hace 30 minutos o más**, aun cuando no hayan sido validados (códigos expirados).

Para iniciar el programador en desarrollo ejecútalo en un proceso secundario:

```bash
php artisan schedule:work
```

Si deseas ejecutar esta limpieza de forma manual e inmediata:

```bash
php artisan email:clean-verifications
```

---

## Pruebas Automatizadas

El proyecto incluye un set completo de pruebas que validan el comportamiento de solicitud, envío, validación, expiración y limpieza del sistema.

Para ejecutar las pruebas:

```bash
php artisan test
```

---

## Comandos Principales de Artisan

| Tarea / Acción | Comando Artisan | Con `task` / `task.ps1` |
| :--- | :--- | :--- |
| Iniciar Servidor | `php artisan serve` | `php artisan serve` o `.\task.ps1 serve` |
| Ejecutar Tests | `php artisan test` | `.\task.ps1 test` |
| Migrar Base de Datos | `php artisan migrate` | `.\task.ps1 migrate` |
| Iniciar Scheduler | `php artisan schedule:work` | `.\task.ps1 schedule` |
| Limpieza Manual | `php artisan email:clean-verifications` | `.\task.ps1 clean-db` |

