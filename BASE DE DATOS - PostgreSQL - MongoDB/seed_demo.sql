-- Solo en una base de demostración vacía, después de schema.sql y procedimientos.sql.
-- Desde esta carpeta, con la conexión de prueba seleccionada: psql -v ON_ERROR_STOP=1 -f seed_demo.sql
BEGIN;

DO $$
BEGIN
  IF EXISTS (SELECT FROM usuarios) THEN
    RAISE EXCEPTION 'La demo requiere una base sin usuarios. No se insertaron datos.';
  END IF;
END $$;

-- Cuentas ficticias. Cada una usa una sal diferente en el formato de PasswordUtil.
INSERT INTO usuarios (nombre, correo, rol, contrasena, fecha_registro) VALUES
  ('Lucía Prado', 'estudiante@unitalent.example', 'ESTUDIANTE', 'PndFvr42NzAR7T/h8YCFFQ==$Hdbq4L2w6O4W23/fKfhbD5tTx/yfxNxJg5enCx5YnDE=', '2026-11-01'),
  ('Diego Lagos', 'admin@unitalent.example', 'ADMIN', 'vkISEeA45hBAatnhkOKsGw==$/QBS5+FEAwKtCm/NY3BeKPhmYeLEcc09BXxL5iExUcI=', '2026-11-01'),
  ('Inés Ríos', 'empresa@unitalent.example', 'EMPRESA', 'rSj0gvW27vo9xNNgDqhxpw==$kX3tBZrClrIv/PWxRlLgoWTUaDNm8NzTJEuMRNU+irs=', '2026-11-01'),
  ('Salvador Peña', 'via@unitalent.example', 'EMPRESA', 'tOhsMFUTmIPZNFFpwIjjoA==$MM8OiL0AoUcOYxNhy4j9VQ7ZkmxasbL2ExqYD70R9AY=', '2026-11-01'),
  ('Martina Vera', 'tinta@unitalent.example', 'EMPRESA', 'FYTPUw2KY821+GIsQvqoUA==$h4HuE3kT09WWlM4YMiYhZtVkwMFBcA5tY6uFUfyO0L4=', '2026-11-01'),
  ('Nicolás Cano', 'brote@unitalent.example', 'EMPRESA', 'iPCcRkk2y4L1OQhw56kCrw==$/fAtH3cH7VRxHUTl31eeMX/s51LSQSEQQ7kCVWz+g94=', '2026-11-01');

INSERT INTO estudiantes (id_usuario, carrera, ciclo)
SELECT id_usuario, 'Ingeniería de Sistemas', 8 FROM usuarios WHERE correo = 'estudiante@unitalent.example';

INSERT INTO empresas (id_usuario, nombre_empresa, rubro)
SELECT u.id_usuario, d.empresa, d.rubro
FROM (VALUES
  ('empresa@unitalent.example', 'Estudio Mirador', 'Software educativo'),
  ('via@unitalent.example', 'Vía Circular', 'Movilidad urbana'),
  ('tinta@unitalent.example', 'Tinta Norte', 'Diseño editorial'),
  ('brote@unitalent.example', 'Brote Andino', 'Agricultura de precisión')
) AS d(correo, empresa, rubro)
JOIN usuarios u USING (correo);

-- Las vacantes de la aplicación se consultan en PostgreSQL.
INSERT INTO ofertas (id_empresa, titulo, carrera, modalidad, fecha_publicacion, descripcion)
SELECT e.id_empresa, d.titulo, d.carrera, d.modalidad, d.fecha, d.descripcion
FROM (VALUES
  ('Estudio Mirador', 'Practicante de desarrollo web', 'Ingeniería de Sistemas', 'Hibrido', DATE '2026-11-27',
   $texto$Crea herramientas para que los docentes organicen las tutorías del semestre.

Responsabilidades
• Construir formularios accesibles con HTML y JavaScript.
• Probar los cambios con el equipo de diseño y documentar errores.

Requisitos
Conocimientos de Git, CSS y consumo de APIs.

24 horas semanales · Dos días en Lima.$texto$),
  ('Vía Circular', 'Asistente de análisis de datos', 'Estadística', 'Remoto', DATE '2026-11-25',
   $texto$Ayuda a entender cómo cambian los viajes al campus a lo largo del día.

Responsabilidades
• Depurar registros de viajes con SQL.
• Preparar un informe de demanda por ruta y horario.

Requisitos
Manejo básico de Python y hojas de cálculo.

20 horas semanales · Horario flexible.$texto$),
  ('Tinta Norte', 'Practicante de diseño editorial', 'Diseño Gráfico', 'Presencial', DATE '2026-11-23',
   $texto$Trabaja en la próxima colección de guías ilustradas para bibliotecas escolares.

Responsabilidades
• Diagramar capítulos y preparar originales para imprenta.
• Revisar el contraste y la legibilidad de las ilustraciones.

Requisitos
Portafolio académico y manejo de InDesign.

25 horas semanales · Arequipa.$texto$),
  ('Estudio Mirador', 'Practicante de calidad de software', 'Ingeniería de Sistemas', 'Remoto', DATE '2026-11-21',
   $texto$Prueba el aula virtual antes del inicio de clases.

Responsabilidades
• Diseñar casos de prueba para matrículas y evaluaciones.
• Registrar incidencias reproducibles y verificar las correcciones.

Requisitos
Nociones de pruebas funcionales y consultas SQL.

20 horas semanales · Turno de mañana.$texto$),
  ('Brote Andino', 'Practicante de sistemas de riego', 'Ingeniería Electrónica', 'Presencial', DATE '2026-11-19',
   $texto$Participa en el seguimiento del consumo de agua en parcelas experimentales.

Responsabilidades
• Calibrar sensores de humedad con supervisión técnica.
• Comparar las lecturas de campo con los datos del sistema.

Requisitos
Electrónica básica y programación de microcontroladores.

24 horas semanales · Trujillo.$texto$),
  ('Vía Circular', 'Practicante de desarrollo móvil', 'Ingeniería de Sistemas', 'Hibrido', DATE '2026-11-17',
   $texto$Mejora el planificador de rutas para estudiantes que combinan bicicleta y autobús.

Responsabilidades
• Implementar vistas de paradas y recorridos.
• Comprobar el comportamiento de la aplicación sin conexión.

Requisitos
Un proyecto académico en Android o Flutter.

25 horas semanales · Lima.$texto$),
  ('Estudio Mirador', 'Asistente de soporte universitario', 'Ingeniería de Sistemas', 'Hibrido', DATE '2026-11-15',
   $texto$Acompaña a estudiantes y docentes en sus primeras semanas de uso del campus virtual.

Responsabilidades
• Resolver consultas y clasificar incidencias.
• Actualizar las guías de uso con ejemplos breves.

Requisitos
Comunicación escrita y nociones de redes.

20 horas semanales · Lima.$texto$)
) AS d(empresa, titulo, carrera, modalidad, fecha, descripcion)
JOIN empresas e ON e.nombre_empresa = d.empresa;

INSERT INTO postulaciones (id_estudiante, id_oferta, fecha_postulacion, estado)
SELECT e.id_estudiante, o.id_oferta, o.fecha_publicacion + 1, d.estado
FROM (VALUES
  ('Practicante de desarrollo web', 'Enviada'),
  ('Practicante de calidad de software', 'En Proceso'),
  ('Practicante de desarrollo móvil', 'Aceptada'),
  ('Asistente de soporte universitario', 'Rechazada')
) AS d(titulo, estado)
JOIN ofertas o USING (titulo)
JOIN usuarios u ON u.correo = 'estudiante@unitalent.example'
JOIN estudiantes e ON e.id_usuario = u.id_usuario;

COMMIT;
