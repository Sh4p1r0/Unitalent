# UniTalent

Bolsa de trabajo universitaria para buscar prácticas y empleos, publicar vacantes y seguir cada postulación desde el envío hasta la decisión de la empresa.

![Inicio de sesión de UniTalent con selector de perfil](docs/screenshots/login.png)

## Funciones por perfil

| Perfil | Qué puede hacer |
| --- | --- |
| Estudiante | Filtrar ofertas por puesto, carrera y modalidad, postular, consultar el estado de cada solicitud y actualizar su perfil, CV y preferencias. |
| Empresa | Publicar y editar ofertas, cerrar convocatorias, consultar postulantes y actualizar el estado de cada candidatura. |
| Administrador | Consultar los directorios de estudiantes y empresas, revisar las ofertas y comparar las postulaciones por estado y las vacantes por modalidad. |

## Galería

Las cinco capturas se tomaron en escritorio a 1440 × 900. Abre cada imagen para verla a tamaño completo.

| [Inicio de sesión](docs/screenshots/login.png) | [Actividad del estudiante](docs/screenshots/estudiante-dashboard.png) |
| --- | --- |
| ![Acceso por perfil](docs/screenshots/login.png) | ![Indicadores y últimas postulaciones](docs/screenshots/estudiante-dashboard.png) |
| **[Búsqueda de ofertas](docs/screenshots/estudiante-ofertas.png)** | **[Gestión de ofertas](docs/screenshots/empresa-ofertas.png)** |
| ![Filtros y descripción de una vacante](docs/screenshots/estudiante-ofertas.png) | ![Oferta de empresa con acciones de gestión](docs/screenshots/empresa-ofertas.png) |

**[Administración](docs/screenshots/admin-dashboard.png)**

![Gráficos de postulaciones y modalidades con una muestra de las ofertas publicadas](docs/screenshots/admin-dashboard.png)

Las capturas corresponden a una instalación local con datos distintos a los de la demo. El nombre del representante se anonimizó. La imagen de administración reúne el resumen y tres filas de la pestaña Ofertas, que en la aplicación se consultan por separado.

## Tecnologías

| Componente | Implementación |
| --- | --- |
| Servidor | Java 21, Java Servlets, Apache Tomcat y Gson. Maven empaqueta la aplicación como WAR y el proyecto configura la compilación para Java 11. |
| Datos relacionales | PostgreSQL local o en Supabase, con acceso mediante JDBC. Almacena usuarios, perfiles, ofertas y postulaciones. |
| Datos documentales | MongoDB local o MongoDB Atlas para preferencias e historial de búsquedas. |
| Interfaz | HTML, CSS y JavaScript estáticos. Chart.js dibuja los gráficos del panel administrativo. |

## Ejecución local

Necesitas un JDK 21 con `JAVA_HOME` configurado, PostgreSQL y MongoDB. Puedes usar servicios alojados o instancias locales. El repositorio incluye Maven Wrapper. Los ejemplos usan PowerShell, `psql` y `mongosh`. La primera ejecución descarga dependencias y el navegador necesita conexión para cargar Chart.js y las fuentes externas.

### 1. Configurar las conexiones

Desde la raíz del repositorio, crea tu archivo local si todavía no existe.

```powershell
if (-not (Test-Path src/main/resources/db.properties)) {
    Copy-Item src/main/resources/db.properties.example src/main/resources/db.properties
}
```

Edita `src/main/resources/db.properties` con los valores de **tus propias bases de prueba**.

| Propiedades | Valor |
| --- | --- |
| `postgres.host`, `postgres.port`, `postgres.db` | Servidor, puerto y base de datos de PostgreSQL. |
| `postgres.user`, `postgres.password` | Usuario y contraseña de PostgreSQL. |
| `postgres.ssl` | Usa `true` si el proveedor exige SSL. |
| `mongo.uri`, `mongo.db` | URI privada de MongoDB y nombre de la base. Para el ejemplo usa `unitalent` en una instancia de prueba. |

El servidor lee estas propiedades desde el archivo. Git lo ignora. Mantén las credenciales fuera del repositorio y evita distribuir un WAR que contenga tu configuración privada.

### 2. Preparar PostgreSQL

**Usa una base vacía y aislada.** El archivo `schema.sql` elimina las tablas existentes antes de crearlas. Comprueba la conexión antes de ejecutarlo. Los comandos suponen una base de prueba llamada `unitalent_demo` y un usuario con permiso para crear tablas y funciones.

```powershell
Set-Location 'BASE DE DATOS - PostgreSQL - MongoDB'
psql -d unitalent_demo -c "\conninfo"
```

Una vez confirmado el destino, ejecuta los tres archivos en orden.

```powershell
psql -d unitalent_demo -v ON_ERROR_STOP=1 -f schema.sql -f procedimientos.sql -f seed_demo.sql
```

En Supabase también puedes ejecutar cada archivo en el editor SQL de un proyecto vacío. Omite `setup_completo.sql` en esta ruta, ya que incluye otro conjunto de datos.

La demo crea un estudiante, un administrador, cuatro empresas, siete ofertas y cuatro postulaciones. Los estados almacenados son `Enviada`, `En Proceso`, `Aceptada` y `Rechazada`. El script de datos rechaza la carga si ya existen usuarios.

### 3. Preparar MongoDB

Desde la misma carpeta, abre `mongosh` con tu conexión de prueba. Para una instancia local con la configuración predeterminada basta con ejecutar `mongosh`.

En la consola de MongoDB, selecciona una base vacía y ejecuta las instrucciones de `mongo_setup.js` para crear las colecciones e índices. Si elegiste otro nombre en `mongo.db`, ajusta la primera línea.

```javascript
use unitalent
db.createCollection("historial_busquedas")
db.createCollection("preferencias")
db.historial_busquedas.createIndex({ id_estudiante: 1 })
db.preferencias.createIndex({ id_estudiante: 1 }, { unique: true })
```

Para cargar la copia documental de las siete ofertas, ejecuta una vez en la misma sesión de `mongosh` lo siguiente.

```javascript
const demo = JSON.parse(fs.readFileSync("seed_demo_ofertas.json", "utf8"))
db.ofertas.insertMany(demo.ofertas)
db.ofertas.countDocuments()
```

La colección `ofertas` es una muestra opcional para explorar en MongoDB. La aplicación consulta las vacantes en PostgreSQL. Ambas copias son independientes.

### 4. Iniciar Tomcat

Sal de `mongosh` con `exit` y vuelve a la raíz del proyecto.

```powershell
Set-Location ..
.\mvnw.cmd tomcat7:run
```

En Linux o macOS, ejecuta `sh ./mvnw tomcat7:run` desde la raíz. Abre [UniTalent en localhost](http://localhost:8080/UniTalent/login.html) cuando Tomcat termine de arrancar. Para detenerlo, pulsa `Ctrl+C`.

## Cuentas de prueba

Estas cuentas ficticias se crean con `seed_demo.sql`. La contraseña es pública y solo sirve para una instalación aislada de demostración.

| Perfil | Correo | Contraseña de demostración |
| --- | --- | --- |
| Estudiante | `estudiante@unitalent.example` | `CampusDemo!27` |
| Empresa · Estudio Mirador | `empresa@unitalent.example` | `CampusDemo!27` |
| Administrador | `admin@unitalent.example` | `CampusDemo!27` |

Para comprobar la carga, entra como estudiante y revisa las cuatro postulaciones. Luego inicia sesión como empresa para consultar las tres vacantes de Estudio Mirador. En Administración encontrarás el resumen de las siete ofertas.

## Contexto académico

Proyecto final de Ingeniería de Sistemas e Informática de la Universidad Tecnológica del Perú (UTP).
