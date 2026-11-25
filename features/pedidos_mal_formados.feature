# language: es
Característica: Pedidos mal formados
  Como Netflix
  Quiero recibir un error claro cuando mando datos inválidos
  Para saber qué tengo que corregir y no confundirlo con una caída del servidor

  Regla: El cuerpo de un alta tiene que ser un JSON válido

    @wip
    Escenario: PM1 - Cargar una película con un JSON mal formado
      Cuando cargo una película con un cuerpo que no es un JSON válido
      Entonces debería recibir un mensaje de error de JSON inválido

    @wip
    Escenario: PM2 - Cargar una película sin cuerpo
      Cuando cargo una película sin cuerpo
      Entonces debería recibir un mensaje de error de JSON inválido