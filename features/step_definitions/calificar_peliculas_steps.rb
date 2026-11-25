def pendientes_de(telegram_id, imdb_id)
  usuario = RepositorioUsuarios.new.buscar_por_telegram_id(telegram_id.to_i)
  RepositorioCalificacionesPendientes.new.cantidad(usuario_id: usuario.id, imdb_id:)
end

Cuando('Netflix informa que {string} vio {string}') do |email, titulo|
  informar_visualizacion(email, imdb_ids.fetch(titulo))
end

Entonces('la cuenta de Telegram {string} debería tener pendiente calificar {string}') do |telegram_id, titulo|
  expect(pendientes_de(telegram_id, imdb_ids.fetch(titulo))).to eq 1
end

Entonces('la cuenta de Telegram {string} debería tener pendiente calificar {string} una sola vez') do |telegram_id, titulo|
  expect(pendientes_de(telegram_id, imdb_ids.fetch(titulo))).to eq 1
end

def calificar(titulo, puntaje, telegram_id)
  calificacion = { telegram_id: telegram_id.to_i, imdb_id: imdb_ids.fetch(titulo), puntaje: }
  post '/calificaciones', calificacion.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Dado('que Netflix informó que {string} vio {string}') do |email, titulo|
  informar_visualizacion(email, imdb_ids.fetch(titulo))
  expect(last_response.status).to eq 201
end

Cuando('califico {string} con {int} desde la cuenta de Telegram {string}') do |titulo, puntaje, telegram_id|
  calificar(titulo, puntaje, telegram_id)
end

Dado('que califiqué {string} con {int} desde la cuenta de Telegram {string}') do |titulo, puntaje, telegram_id|
  calificar(titulo, puntaje, telegram_id)
  expect(last_response.status).to eq 201
end

Entonces('la calificación de {string} para la cuenta de Telegram {string} debería ser {int}') do |titulo, telegram_id, puntaje|
  usuario = RepositorioUsuarios.new.buscar_por_telegram_id(telegram_id.to_i)
  calificacion = RepositorioCalificaciones.new.de_usuario(usuario)
                                          .find { |una| una.imdb_id == imdb_ids.fetch(titulo) }
  expect(calificacion.puntaje).to eq puntaje
end

Entonces('la cuenta de Telegram {string} no debería tener pendiente calificar {string}') do |telegram_id, titulo|
  expect(pendientes_de(telegram_id, imdb_ids.fetch(titulo))).to eq 0
end

Entonces('debería recibir un mensaje de error de película ya calificada') do
  expect(last_response.status).to eq 409
  expect(JSON.parse(last_response.body)['error']).to eq 'El contenido ya fue calificado'
end

Entonces('debería recibir un mensaje de error de puntaje inválido') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)['error']).to eq 'El puntaje debe ser un número del 1 al 5'
end

Entonces('debería recibir un mensaje de error de película no vista') do
  expect(last_response.status).to eq 403
  expect(JSON.parse(last_response.body)['error']).to eq 'Solo se pueden calificar contenidos vistos'
end

def pendiente_sin_preguntar(telegram_id, titulo)
  get '/calificaciones/pendientes'
  expect(last_response.status).to eq 200
  buscada = { 'telegram_id' => telegram_id.to_i, 'imdb_id' => imdb_ids.fetch(titulo),
              'titulo' => titulo }
  JSON.parse(last_response.body).find { |pendiente| pendiente.slice(*buscada.keys) == buscada }
end

Dado('que el bot ya le preguntó a la cuenta de Telegram {string} por {string}') do |telegram_id, titulo|
  pendiente = pendiente_sin_preguntar(telegram_id, titulo)
  expect(pendiente).not_to be_nil
  patch "/calificaciones/pendientes/#{pendiente['id']}", { preguntada: true }.to_json,
        { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq 200
end

Cuando('el bot consulta las calificaciones pendientes sin preguntar') do
  get '/calificaciones/pendientes'
end

Entonces('no debería recibir {string} para la cuenta de Telegram {string}') do |titulo, telegram_id|
  expect(last_response.status).to eq 200
  recibidas = JSON.parse(last_response.body).map { |p| [p['telegram_id'], p['imdb_id']] }
  expect(recibidas).not_to include([telegram_id.to_i, imdb_ids.fetch(titulo)])
end

Cuando('el bot marca como preguntada una calificación pendiente que no existe') do
  patch '/calificaciones/pendientes/999999', { preguntada: true }.to_json,
        { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('debería recibir un mensaje de error de calificación pendiente inexistente') do
  expect(last_response.status).to eq 404
  expect(JSON.parse(last_response.body)).to eq('error' => 'La calificación pendiente no existe')
end
