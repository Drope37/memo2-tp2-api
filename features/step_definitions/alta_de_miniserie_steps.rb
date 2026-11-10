def cargar_miniserie(imdb_id: 'tt7366338', titulo: 'Chernobyl', genero: 'Drama', anio: '2019',
                     director: 'Johan Renck')
  miniserie = {
    imdb_id: imdb_id,
    titulo: titulo,
    generos: [genero],
    anio: anio.to_i,
    directores: [director]
  }

  post '/miniseries', miniserie.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('cargo una miniserie con imdb id: {string}, título: {string}, género: {string}, año: {string} y director: {string}') do |imdb_id, titulo, genero, anio, director|
  cargar_miniserie(imdb_id: imdb_id, titulo: titulo, genero: genero, anio: anio, director: director)
end

Entonces('la miniserie {string} debería quedar registrada con fecha de alta {string}') do |titulo, fecha_alta|
  expect(last_response.status).to eq 201
  miniserie = JSON.parse(last_response.body)
  expect(miniserie['titulo']).to eq titulo
  expect(miniserie['fecha_alta']).to eq fecha_alta

  miniseries = RepositorioContenidos.new.all
  expect(miniseries.size).to eq 1
  expect(miniseries.first.titulo).to eq titulo
  expect(miniseries.first.fecha_alta).to eq Date.parse(fecha_alta)
end

def cargar_miniserie_sin(campo)
  miniserie = {
    imdb_id: 'tt7366338',
    titulo: 'Chernobyl',
    generos: ['Drama'],
    anio: 2019,
    directores: ['Johan Renck']
  }
  miniserie.delete(campo)

  post '/miniseries', miniserie.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('cargo una miniserie sin imdb id') do
  cargar_miniserie_sin(:imdb_id)
end

Cuando('cargo una miniserie sin título') do
  cargar_miniserie_sin(:titulo)
end

Cuando('cargo una miniserie sin género') do
  cargar_miniserie_sin(:generos)
end

Cuando('cargo una miniserie sin año') do
  cargar_miniserie_sin(:anio)
end

Cuando('cargo una miniserie sin director') do
  cargar_miniserie_sin(:directores)
end

Entonces('debería recibir un mensaje de error de alta de miniserie') do
  expect(last_response.status).to eq 400

  error = JSON.parse(last_response.body)
  expect(error['error']).to eq(
    'Los campos imdb_id, titulo, generos, anio y directores son obligatorios'
  )
  expect(RepositorioContenidos.new.all).to be_empty
end

Cuando('cargo una miniserie con género: {string}') do |genero|
  cargar_miniserie(genero: genero)
end

Dado('cargo la miniserie {string}') do |titulo|
  cargar_miniserie('tt7366338', titulo, 'Drama', '2019', 'Johan Renck')
  expect(last_response.status).to eq 201
end

Cuando('cargo otra vez la miniserie {string} con los mismos datos') do |titulo|
  cargar_miniserie('tt7366338', titulo, 'Drama', '2019', 'Johan Renck')
end

Entonces('debería recibir un mensaje de error de miniserie duplicada') do
  expect(last_response.status).to eq 400

  error = JSON.parse(last_response.body)
  expect(error['error']).to eq('La miniserie ya está registrada en el sistema')
  expect(RepositorioContenidos.new.all).to have_attributes(size: 1)
end
