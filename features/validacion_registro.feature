# language: es

Característica: Validaciones de Registro
  Como usuario
  Quiero que el bot me avise si mi mail no es válido
  Para poder corregirlo

  Antecedentes:
    Dado que la cuenta de Telegram "1001" no está registrada

  Regla: Formato del mail

    Escenario: VR1 - Registrarse con un mail válido
      Cuando me registro desde la cuenta de Telegram "1001" con el mail "juan@mail.com"
      Entonces la cuenta de Telegram "1001" debería quedar vinculada al mail "juan@mail.com"

    Escenario: VR2 - Registrarse con un mail sin @
      Cuando me registro desde la cuenta de Telegram "1001" con el mail "juan.mail.com"
      Entonces debería recibir un mensaje de error de mail inválido
      Y la cuenta de Telegram "1001" no debería quedar registrada

    Escenario: VR3 - Registrarse con un mail sin dominio
      Cuando me registro desde la cuenta de Telegram "1001" con el mail "juan@"
      Entonces debería recibir un mensaje de error de mail inválido

    Escenario: VR4 - Registrarse con un mail sin nombre
      Cuando me registro desde la cuenta de Telegram "1001" con el mail "@mail.com"
      Entonces debería recibir un mensaje de error de mail inválido

    Escenario: VR5 - Registrarse con un mail vacío
      Cuando me registro desde la cuenta de Telegram "1001" con el mail ""
      Entonces debería recibir un mensaje de error de mail inválido

    Escenario: VR6 - Registrarse con un mail con espacios en el medio
      Cuando me registro desde la cuenta de Telegram "1001" con el mail "juan @mail.com"
      Entonces debería recibir un mensaje de error de mail inválido

    Escenario: VR7 - Registrarse con un mail con dos arrobas
      Cuando me registro desde la cuenta de Telegram "1001" con el mail "juan@@mail.com"
      Entonces debería recibir un mensaje de error de mail inválido

    Escenario: VR8 - Registrarse con espacios y mayúsculas en el mail
      Cuando me registro desde la cuenta de Telegram "1001" con el mail " Juan@Mail.com "
      Entonces la cuenta de Telegram "1001" debería quedar vinculada al mail "juan@mail.com"

  Regla: Mail único

    Escenario: VR9 - Registrarse con un mail vinculado a otra cuenta de Telegram
      Dado que la cuenta de Telegram "2002" está registrada con el mail "juan@mail.com"
      Cuando me registro desde la cuenta de Telegram "1001" con el mail "juan@mail.com"
      Entonces debería recibir un mensaje de error de mail ya registrado
      Y la cuenta de Telegram "1001" no debería quedar registrada

    Escenario: VR10 - Registrarse con un mail vinculado a otra cuenta con distintas mayúsculas
      Dado que la cuenta de Telegram "2002" está registrada con el mail "juan@mail.com"
      Cuando me registro desde la cuenta de Telegram "1001" con el mail "JUAN@mail.com"
      Entonces debería recibir un mensaje de error de mail ya registrado

  Regla: La cuenta de Telegram es un número

    @wip
    Escenario: VR11 - Registrarse con una cuenta de Telegram que no es un número
      Cuando me registro con la cuenta de Telegram en texto "juan" y el mail "juan@mail.com"
      Entonces debería recibir un mensaje de error de cuenta de Telegram que no es un número