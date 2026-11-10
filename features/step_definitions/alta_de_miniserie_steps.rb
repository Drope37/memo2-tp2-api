def cargar_miniserie(imdb_id, titulo, genero, anio, director)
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
  cargar_miniserie(imdb_id, titulo, genero, anio, director)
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

Cuando('cargo una miniserie sin título') do
  miniserie = {
    imdb_id: 'tt7366338',
    generos: ['Drama'],
    anio: 2019,
    directores: ['Johan Renck']
  }

  post '/miniseries', miniserie.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('debería recibir un mensaje de error de alta de miniserie') do
  expect(last_response.status).to eq 400

  error = JSON.parse(last_response.body)
  expect(error['error']).to eq(
    'Los campos imdb_id, titulo, generos, anio y directores son obligatorios para dar de alta una miniserie.'
  )
  expect(RepositorioContenidos.new.all).to be_empty
