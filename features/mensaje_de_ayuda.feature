# language: es
Característica: Mensaje de ayuda
  Como usuario
  Quiero que el bot me diga qué puedo pedirle
  Para saber cómo usarlo cuando no entiende lo que le escribí

  Antecedentes:
    Dado que la cuenta de Telegram de Juan está registrada con el mail "juan@mail.com"

  Regla: Si el bot no entiende el pedido de una cuenta registrada, le muestra lo que puede pedirle

    @wip
    Escenario: AY1 - Pedido que el bot no entiende
      Cuando Juan le escribe al bot "¿va a llover hoy?"
      Entonces el bot debería decirle que no puede ayudarlo con eso
      Y debería mostrarle lo que puede pedirle

  Regla: El saludo a una cuenta registrada también le muestra lo que puede pedirle

    @wip
    Escenario: AY2 - Saludo con /start
      Cuando Juan le escribe al bot "/start"
      Entonces el bot debería saludarlo por su nombre
      Y debería mostrarle lo que puede pedirle

    @wip
    Escenario: AY3 - Saludo con "Hola"
      Cuando Juan le escribe al bot "Hola"
      Entonces el bot debería saludarlo por su nombre
      Y debería mostrarle lo que puede pedirle

  Regla: A una cuenta no registrada se le sigue pidiendo el mail

    @wip
    Escenario: AY4 - Una cuenta no registrada escribe algo que el bot no entiende
      Dado que la cuenta de Telegram de Pedro no está registrada
      Cuando Pedro le escribe al bot "¿va a llover hoy?"
      Entonces el bot debería pedirle el mail
