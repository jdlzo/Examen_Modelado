Examen práctico de DevOps
Del entorno local al despliegue continuo
18–19 DIC 2026 / EXAMEN PRÁCTICO · DEVOPS 1 / 2
Del viernes 18 a las 15:00 al sábado 19 de diciembre de 2026 a las 23:59 · Ecuador continental
Trabaja de forma individual. Elige un solo proyecto y guarda datos desde su formulario en PostgreSQL
de Supabase. Demuestra que un cambio enviado con Git pasa las pruebas y llega automáticamente a
producción.
Elige un proyecto
Pomelo / Proyectos y horas github.com/israelgo93/is505-pomelo/tree/examen
Registra una sesión en un proyecto y comprueba cómo cambia el porcentaje de horas usadas.
Pase / Eventos y entradas QR github.com/israelgo93/is505-qr/tree/examen
Crea un evento, emite una entrada y comprueba que el mismo código no permita dos ingresos.
Tablero de sprints / Historias y avance github.com/israelgo93/is505-tareas/tree/examen
Asigna una historia a un sprint y comprueba el avance al marcarla como terminada.
La rama examen de cada proyecto incluye un formulario, una API en Node.js y un script SQL. Usa esa versión en
GitHub, GitLab o Bitbucket y conserva la licencia y los créditos.
Qué debes hacer
01 Aplicación local y Supabase
Instala y ejecuta la aplicación. Prepara tu base en Supabase con el script SQL. Prueba el formulario, verifica
que la API guarde el dato y muestra cómo se relacionan dos tablas del proyecto.
02 Contenedor local
Construye tu imagen de Docker y ejecuta la aplicación en un contenedor. Repite la prueba y verifica que
los datos sigan disponibles al reiniciarlo.
03 Integración continua (CI)
Añade una prueba automática de una regla del proyecto. Cada push debe activar las pruebas y la
compilación con GitHub Actions o una herramienta equivalente. Si una prueba falla, la versión debe
quedar fuera de producción.
04 Despliegue continuo (CD)
Publica una versión en Vercel y haz una mejora visible. Al enviar el cambio a la rama de producción, debe
publicarse automáticamente si supera las pruebas. Verifica la mejora y guarda un dato desde la URL
pública.
Puedes usar GitHub Free con repositorio público, Supabase Free y Vercel Hobby dentro de sus cuotas gratuitas. No
registres tarjetas ni actives servicios de pago. Usa solo datos ficticios. Mantén las claves y contraseñas fuera del
repositorio, las capturas y el video