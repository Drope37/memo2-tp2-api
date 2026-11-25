# language: es
Característica: Opinión del usuario a partir de sus calificaciones
  Como Netflix
  Quiero saber la opinión de cada usuario sobre lo que calificó
  Para conocer sus preferencias y poder recomendarle contenido

  Antecedentes:
    Dado que la cuenta de Telegram "1001" está registrada con el mail "juan@mail.com"

  Regla: La opinión sale de los percentiles de las calificaciones del usuario

    Escenario: OP1 - Diez calificaciones divididas en Super Like, Like y Dislike
      Dado que Juan calificó diez contenidos con 5, 5, 4, 4, 4, 4, 3, 3, 2 y 2
      Cuando Netflix consulta qué opinión corresponde a cada puntaje de Juan
      Entonces 5 debería ser Super Like
      Y 4 debería ser Like
      Y 3 debería ser Dislike
      Y 2 debería ser Dislike

  Regla: Un puntaje que ya tiene una opinión más alta la conserva

    Escenario: OP2 - Un puntaje que cae en el tramo de Like y en el de Dislike
      Dado que Juan calificó diez contenidos con 5, 5, 4, 4, 3, 3, 3, 2, 1 y 1
      Cuando Netflix consulta qué opinión corresponde a cada puntaje de Juan
      Entonces 5 debería ser Super Like
      Y 4 y 3 deberían ser Like
      Y 2 y 1 deberían ser Dislike

    Escenario: OP3 - Un puntaje que cae en el tramo de Super Like y en el de Like
      Dado que Juan calificó diez contenidos con 5, 4, 4, 3, 3, 3, 2, 2, 1 y 1
      Cuando Netflix consulta qué opinión corresponde a cada puntaje de Juan
      Entonces 5 y 4 deberían ser Super Like
      Y 3 debería ser Like
      Y 2 y 1 deberían ser Dislike

  Regla: Opinión sobre un contenido

    Escenario: OP4 - Opinión sobre un contenido calificado
      Dado que Juan calificó "Matrix" con 4
      Y que Juan calificó otros nueve contenidos con 5, 5, 4, 4, 4, 3, 3, 2 y 2
      Cuando Netflix consulta la opinión de Juan sobre "Matrix"
      Entonces la opinión debería ser Like

    Escenario: OP5 - Opinión sobre un contenido que no calificó
      Dado que Juan calificó "Matrix" con 4
      Y que Juan no calificó "Titanic"
      Cuando Netflix consulta la opinión de Juan sobre "Titanic"
      Entonces la opinión debería ser Sin definir

    Escenario: OP6 - Misma regla para películas, series y miniseries
      Dado que Juan calificó la miniserie "Chernobyl" con 5
      Y que Juan calificó cuatro películas con 4, 3, 2 y 1
      Cuando Netflix consulta la opinión de Juan sobre "Chernobyl"
      Entonces la opinión debería ser Super Like

  Regla: La opinión se recalcula con cada calificación nueva

    Escenario: OP7 - Una calificación nueva cambia una opinión anterior
      Dado que Juan calificó "Matrix" con 4
      Y que Juan calificó otros cuatro contenidos con 5, 3, 2 y 1
      Y que la opinión de Juan sobre "Matrix" es Like
      Cuando Juan califica cinco contenidos más con 2
      Entonces la opinión de Juan sobre "Matrix" debería ser Super Like

  Regla: Pocas calificaciones o todas iguales

    Escenario: OP8 - Una sola calificación
      Dado que Juan calificó "Matrix" con 4
      Cuando Netflix consulta la opinión de Juan sobre "Matrix"
      Entonces la opinión debería ser Super Like

    Escenario: OP9 - Cantidad de calificaciones que no da un número entero
      Dado que Juan calificó tres contenidos con 5, 3 y 1
      Cuando Netflix consulta qué opinión corresponde a cada puntaje de Juan
      Entonces 5 debería ser Super Like
      Y 3 debería ser Like
      Y 1 debería ser Dislike

    Escenario: OP10 - Todas las calificaciones iguales
      Dado que Juan calificó cinco contenidos con 4
      Cuando Netflix consulta qué opinión corresponde a cada puntaje de Juan
      Entonces 4 debería ser Super Like

  Regla: La opinión se consulta con el mail de un usuario registrado y el imdb id

    @wip
    Escenario: OP11 - Consultar la opinión de un mail no registrado
      Cuando Netflix consulta la opinión de "ana@mail.com" sobre "tt0133093"
      Entonces debería recibir un mensaje de error de usuario no registrado

    @wip
    Escenario: OP12 - Consultar la opinión sin el mail
      Cuando Netflix consulta la opinión sobre "tt0133093" sin el mail
      Entonces debería recibir un mensaje de error de mail requerido

    @wip
    Escenario: OP13 - Consultar la opinión sin el imdb id
      Cuando Netflix consulta la opinión de "juan@mail.com" sin el imdb id
      Entonces debería recibir un mensaje de error de imdb id requerido