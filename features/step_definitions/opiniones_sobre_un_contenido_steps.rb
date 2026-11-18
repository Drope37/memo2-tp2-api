CUENTAS = { 'Juan' => ['1001', 'juan@mail.com'], 'Ana' => ['1002', 'ana@mail.com'] }.freeze
# Con una sola calificación la opinión es Super Like; con 1, 5 y 5, el 1 es Dislike.
PUNTAJES_PARA_LA_OPINION = { 'Super Like' => [5], 'Dislike' => [1, 5, 5] }.freeze

Dado(/^que (Juan|Ana) calificó "([^"]*)" y para (?:él|ella) es (Super Like|Dislike)$/) do |nombre, titulo, opinion|
  telegram_id, email = CUENTAS.fetch(nombre)
  puntaje, *otros_puntajes = PUNTAJES_PARA_LA_OPINION.fetch(opinion)
  calificar_desde(telegram_id, email, titulo, puntaje)
  otros_puntajes.each_with_index do |otro_puntaje, indice|
    otro_titulo, = cargar_pelicula_adicional((telegram_id.to_i * 10) + indice)
    calificar_desde(telegram_id, email, otro_titulo, otro_puntaje)
  end
  verificar_opinion_de(titulo, opinion, email:)
end

def calificar_desde(telegram_id, email, titulo, puntaje)
  informar_visualizacion(email, imdb_ids.fetch(titulo))
  expect(last_response.status).to eq 201
  calificar(titulo, puntaje, telegram_id)
  expect(last_response.status).to eq 201
end

Dado('que nadie calificó {string}') do |_titulo|
  # En los antecedentes no hay calificaciones: no hace falta preparar nada.
end

Cuando('Netflix consulta las opiniones sobre {string}') do |titulo|
  get "/contenidos/#{imdb_ids.fetch(titulo)}/opiniones"
end

Cuando('Netflix consulta las opiniones sobre un contenido que no existe') do
  get '/contenidos/tt9999999/opiniones'
end

Entonces('debería ver {string}') do |opinion|
  expect(last_response.status).to eq 200
  expect(opiniones_recibidas).to eq [opinion]
end

Entonces('debería ver {string} y {string}') do |una_opinion, otra_opinion|
  expect(last_response.status).to eq 200
  expect(opiniones_recibidas).to match_array [una_opinion, otra_opinion]
end

Entonces('debería recibir una lista vacía') do
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to eq []
end

Entonces('debería recibir un error de contenido inexistente') do
  expect(last_response.status).to eq 404
  expect(JSON.parse(last_response.body)).to eq('error' => 'El contenido no existe')
end

Entonces('debería ver la opinión de {string} sobre la miniserie') do |email|
  expect(last_response.status).to eq 200
  opiniones = JSON.parse(last_response.body)
  expect(opiniones.map { |opinion| opinion['email'] }).to eq [email]
  expect(['Super Like', 'Like', 'Dislike']).to include(opiniones.first['opinion'])
end

def opiniones_recibidas
  JSON.parse(last_response.body).map { |opinion| "#{opinion['email']}: #{opinion['opinion']}" }
end
