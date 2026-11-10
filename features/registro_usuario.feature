# language: es
Característica: Registro de Usuario
  Como usuario
  Quiero vincular mi mail cuando saludo al bot por primera vez
  Para que Netflix pueda identificarme

  Regla: Mail vinculado a la cuenta de Telegram

    @wip @indev
    Escenario: RU1 - Registrarse con un mail
      Dado que la cuenta de Telegram "1001" no está registrada
      Cuando me registro desde la cuenta de Telegram "1001" con el mail "juan@mail.com"
      Entonces la cuenta de Telegram "1001" debería quedar vinculada al mail "juan@mail.com"

    @wip
    Escenario: RU2 - Registrarse con una cuenta ya registrada
      Dado que la cuenta de Telegram "1001" está registrada con el mail "juan@mail.com"
      Cuando me registro desde la cuenta de Telegram "1001" con el mail "otro@mail.com"
      Entonces debería recibir un mensaje de error de cuenta ya registrada
      Y la cuenta de Telegram "1001" debería quedar vinculada al mail "juan@mail.com"

  Regla: Datos obligatorios

    @wip
    Escenario: RU3 - Registrarse sin mail
      Dado que la cuenta de Telegram "1001" no está registrada
      Cuando me registro desde la cuenta de Telegram "1001" sin mail
      Entonces debería recibir un mensaje de error de mail requerido
      Y la cuenta de Telegram "1001" no debería quedar registrada

    @wip
    Escenario: RU4 - Registrarse sin cuenta de Telegram
      Cuando me registro sin cuenta de Telegram con el mail "juan@mail.com"
      Entonces debería recibir un mensaje de error de cuenta requerida
