# Panel de Control y Reportes F.C.S. — Implementación DevOps y CI/CD

Sistema web empresarial para la gestión de empleados, áreas, maquilas, generación de códigos QR (`endroid/qr-code`) y exportación de reportes a Excel (`phpoffice/phpspreadsheet`), modernizado bajo una arquitectura contenedorizada con integración y despliegue continuo.

## Stack Tecnológico
- **Frontend:** HTML5, CSS3 (Vanilla), JavaScript (ES6+)
- **Backend:** PHP 8.2 (Apache con `mod_rewrite`, `mod_headers` y cabeceras de seguridad CSP/HSTS)
- **Base de Datos:** MySQL 8.0 (`utf8mb4`)
- **Contenedores y Orquestación:** Docker y Docker Compose (estrategia *Rolling Update* con *rollback* automático)
- **CI/CD y Aseguramiento de Calidad:** GitHub Actions, PHPUnit, PHP_CodeSniffer (PSR-12), auditoría de secretos y Smoke Tests automatizados

## Estructura de Automatización en el Repositorio
1. **Flujo de Trabajo (Pipeline CI/CD):** `.github/workflows/ci-cd.yml`
2. **Entorno de Liberación (Staging):** `Dockerfile`, `docker-compose.staging.yml`, `php.ini`, `.htaccess` y `.env.example`
3. **Pruebas Automatizadas (Unitarias, Seguridad y Humo):** `phpunit.xml`, `phpcs.xml`, `health.php`, `tests/Unit/`, `tests/Security/` y `scripts/smoke-test.sh`
4. **Despliegue Continuo y Reversión:** `docker-compose.prod.yml` y `scripts/deploy.sh`

## Flujo Gitflow y Entornos
- **`develop`:** Ejecuta pruebas unitarias/seguridad (PHPUnit), análisis estático PSR-12 (`phpcs`), auditoría de secretos y despliegue de verificación en el entorno **`staging`** con Smoke Tests y control de latencia (`< 2.0s`).
- **`main`:** Además de las validaciones anteriores, publica la imagen Docker versionada en GitHub Container Registry (`ghcr.io/lugalnt/proyecto_qr`) bajo el entorno **`production`**.

## Características Funcionales del Sistema F.C.S.
- **Gestión de Usuarios:** Control de acceso por roles para Administradores y Personal de Maquila.
- **Configuración de Áreas y C.A.R. Dinámicos:** Puntos de control configurables ("Cosas A Revisar") con valores booleanos (Ok/No Ok), rangos numéricos, texto y fechas.
- **Generación de QR y Reportes:** Códigos QR únicos por área, dashboard en tiempo real con filtros avanzados y exportación a Excel.

## Ejecución Local del Entorno de Liberación (Docker)
```bash
cp .env.example .env
docker compose -f docker-compose.staging.yml up -d --build
./scripts/smoke-test.sh http://localhost:8080
```

## Instalación Tradicional (XAMPP)
1. Clona el repositorio en `XAMPP/htdocs`.
2. Importa la base de datos SQL desde `exportsDB/`.
3. Configura las variables de conexión en `.env` (o `conn.php` / `config/db.php`).
4. Ejecuta `composer install` y accede a `login.php`.
