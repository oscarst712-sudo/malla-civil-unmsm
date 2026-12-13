# Malla interactiva · Ingeniería Civil UNMSM

Un solo archivo (`index.html`) con los planes 2018 y 2023. No necesita servidor ni compilar nada.

## Qué hace
- Cambia entre el plan 2023 y el 2018.
- El círculo de cada curso lo marca como aprobado. El avance se guarda en el navegador de cada estudiante.
- Los cursos cuyos prerrequisitos no has aprobado salen atenuados. Al pasar el cursor por un curso, se resalta lo que pide (borde amarillo) y lo que abre (borde punteado). No se pueden marcar como aprobados ni agregar a la matrícula hasta aprobar lo que piden; al desmarcar un curso, también se desmarcan los que dependían de él.
- Al tocar un curso se abre su ficha: horas, créditos, prerrequisitos, qué abre y opiniones.
- Cada persona deja una opinión por curso (estrellas, dificultad del 1 al 5, semestre y comentario) y puede editarla o borrarla.
- Las opiniones se comparten entre los dos planes cuando el curso se llama igual en ambos (por ejemplo, Concreto Armado I).
- Puedes colorear la malla por área, por dificultad o por valoración. La vista por dificultad funciona como un mapa de calor.
- Tiene buscador, filtro por área y una lista de electivos por especialidad.
- **Equivalencias 2018 → 2023:** muestra una tabla referencial (no oficial) y pasa tu avance del 2018 al 2023 con un botón.
- **Simulador de matrícula:** armas tu matrícula del próximo ciclo. Te avisa si te falta algún requisito o si pasas el máximo de créditos (22 por defecto, editable), y puede sugerirte una.
- **Compartir avance:** genera un código corto (por ejemplo `M23-…`) que guarda tus cursos aprobados, para llevarlo a otro dispositivo.
- **Mi avance:** porcentaje de la carrera, créditos y cursos que faltan, "Lo que ya superaste" (los cursos aprobados que otros califican como más difíciles o que pedían la cadena de requisitos más larga) y los cursos aprobados ciclo por ciclo. Se puede guardar como imagen.
- **Votos de "útil":** las opiniones más votadas salen primero.
- **Etiquetas rápidas:** "Mucha teoría", "Examen difícil", "Trabajo en grupo" y otras, hasta 4 por opinión.
- **Banco de recursos:** enlaces https a apuntes, exámenes pasados, videos o libros, por curso.
- **Ruta crítica:** resalta los cursos que te atrasan si los jalas y te dice cuántos ciclos te faltan como mínimo. En la ficha de cada curso aparece su holgura.
- **Estadísticas por ciclo:** dificultad promedio por ciclo, el ciclo más pesado, los cursos más difíciles y mejor valorados, y las etiquetas más usadas.
- **Moderación:** botón de reportar (3 reportes de personas distintas ocultan el comentario) y bloqueo de comentarios que nombran a un profesor ("Profe X", "Ing. X", "Dr. X"…).

## Publicarla para todo el mundo (gratis)

### 1. Opiniones: Supabase
1. Crea una cuenta en https://supabase.com y luego un proyecto nuevo.
2. Ve a Authentication → Sign In / Providers y activa **Allow anonymous sign-ins**. Así cualquiera opina sin crear una cuenta.
3. En SQL Editor, pega `supabase.sql` y ejecútalo.
4. En Settings → API, copia la **Project URL** y la clave **anon public**.
5. En `index.html`, rellena estas dos líneas:
   ```js
   const SUPABASE_URL = "https://xxxx.supabase.co";
   const SUPABASE_ANON_KEY = "eyJ...";
   ```
   La clave anon es pública por diseño. Lo que protege los datos son las reglas (RLS) que crea `supabase.sql`.

### 2. La página: GitHub Pages
1. Crea un repositorio público, por ejemplo `malla-civil-unmsm`.
2. Sube `index.html`.
3. Ve a Settings → Pages → Branch: `main` / root → Save.
4. Queda en `https://TU-USUARIO.github.io/malla-civil-unmsm/`.

Netlify y Vercel también sirven: solo tienes que arrastrar la carpeta.

### Moderación
Si un comentario o recurso es ofensivo, ve a Supabase → Table Editor → `resenas` (o `recursos`) y pon `oculto = true` en esa fila. La tabla `reportes` muestra qué reportó la gente; al final de `supabase.sql` hay una consulta para ordenarlos.

Si ya habías ejecutado la versión anterior de `supabase.sql`, ejecuta la nueva: agrega la columna de etiquetas y las tablas `votos`, `reportes` y `recursos` sin borrar nada.

## Corregir datos
Los cursos están al principio del script, en `PLANES`. Cada curso tiene este formato:
`[código, nombre, ciclo, HT, HP, créditos, área, [prerrequisitos]]`.
Las equivalencias están en `EQ`, como pares `[código 2018, código 2023]`.

Datos corregidos:
- 2023, Diseño de Pavimentos: el requisito usa el código de Mecánica de Suelos (22167DO019). El PDF ponía por error el de Mecánica de Fluidos.
- 2018: "Dibujo Técnico" es el electivo de Estudios Generales del área de Ingeniería INE003 (2 créditos). Se agregó a la lista de electivos generales y quedó como requisito de Geometría Descriptiva, Topografía I y Dibujo Asistido por Computadora.
- 2018: del plan impreso del sistema de la UNMSM se tomaron los códigos de Estudios Generales (INO101 a INO207), los electivos generales INE005 a INE017 y Economía y Finanzas (167049). Taller de Modelos a Escalas y Economía y Finanzas figuraban dos veces en el sistema: la Escuela usa 167089 y 167049 (sin Sociología, que no existe en el plan). Donde ese listado contradice la resolución (R.R. N.° 07019-R-17), se dejó lo que dice la resolución.
