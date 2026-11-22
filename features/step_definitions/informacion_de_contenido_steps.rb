INFORMACION_EN_OMDB = {
  'tt0133093' => {
    titulo: 'The Matrix', anio: '1999', director: 'Lana Wachowski, Lilly Wachowski',
    actores: 'Keanu Reeves, Laurence Fishburne, Carrie-Anne Moss',
    sinopsis: 'A hacker discovers that the world he lives in is a simulation.',
    puntaje_imdb: '8.7'
  },
  'tt0903747' => {
    titulo: 'Breaking Bad', anio: '2008–2013', director: 'N/A',
    actores: 'Bryan Cranston, Aaron Paul, Anna Gunn',
    sinopsis: 'A chemistry teacher diagnosed with cancer starts manufacturing methamphetamine.',
    puntaje_imdb: '9.5'
  },
  'tt7366338' => {
    titulo: 'Chernobyl', anio: '2019', director: 'N/A',
    actores: 'Jessie Buckley, Jared Harris, Stellan Skarsgård',
    sinopsis: 'The story of the 1986 nuclear accident in the Soviet Union.',
    puntaje_imdb: '9.3'
  }
}.freeze

POSTERS_EN_OMDB = { 'tt0133093' => 'https://posters.test/matrix.jpg' }.freeze

def proveedor_de_informacion
  Sinatra::Application.settings.proveedor_de_informacion
end

Dado('que OMDb tiene información de {string}') do |imdb_id|
  proveedor_de_informacion.agregar(imdb_id, INFORMACION_EN_OMDB.fetch(imdb_id))
end

Dado('que OMDb tiene información de {string} con póster') do |imdb_id|
  informacion = INFORMACION_EN_OMDB.fetch(imdb_id).merge(poster: POSTERS_EN_OMDB.fetch(imdb_id))
  proveedor_de_informacion.agregar(imdb_id, informacion)
end

Dado('que OMDb tiene información de {string} sin póster') do |imdb_id|
  proveedor_de_informacion.agregar(imdb_id, INFORMACION_EN_OMDB.fetch(imdb_id).merge(poster: nil))
end

Cuando('pido información de {string} desde la cuenta de Telegram {string}') do |titulo, telegram_id|
  get '/contenidos/informacion', { titulo:, telegram_id: }
end

Entonces('debería recibir el título, el año, el director, los actores, la sinopsis y el puntaje de IMDb que OMDb tiene de {string}') do |imdb_id|
  informacion = INFORMACION_EN_OMDB.fetch(imdb_id).transform_keys(&:to_s)
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body).slice(*informacion.keys)).to eq informacion
end

Entonces('debería recibir el póster que OMDb tiene de {string}') do |imdb_id|
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)['poster']).to eq POSTERS_EN_OMDB.fetch(imdb_id)
end

Entonces('no debería recibir un póster') do
  expect(JSON.parse(last_response.body)).to include('poster' => nil)
end

Dado('que OMDb no tiene información de {string}') do |_imdb_id|
  # El proveedor falso no tiene información de los contenidos que no se le agregaron.
end

Entonces('debería recibir un mensaje de error de información no encontrada') do
  expect(last_response.status).to eq 404
  expect(JSON.parse(last_response.body)).to eq('error' => 'No hay información del contenido')
end

Dado('que OMDb no responde') do
  proveedor_de_informacion.dejar_de_responder
end

Entonces('debería recibir un mensaje de error de servicio externo no disponible') do
  expect(last_response.status).to eq 503
  expect(JSON.parse(last_response.body)).to eq('error' => 'El servicio externo no está disponible')
end
