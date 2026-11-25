Dado('que los géneros configurados son {string}, {string}, {string} y {string}') do |*generos|
  DB[:generos].delete
  repositorio = RepositorioGeneros.new
  generos.each { |genero| repositorio.save(genero) }
end

Dado('que hoy es {string}') do |fecha|
  proveedor = ProveedorDeFechaFija.new(Date.parse(fecha))
  Sinatra::Application.set :proveedor_de_fecha_base, proveedor
  Sinatra::Application.set :proveedor_de_fecha, ProveedorDeFechaFija.new(Date.parse(fecha))
end

def cargar_pelicula(imdb_id: 'tt0133093', titulo: 'Matrix', genero: 'Acción', anio: '1999',
                    director: 'Wachowski')
  pelicula = { imdb_id:, titulo:, generos: [genero], anio: anio.to_i, directores: [director] }
  post '/peliculas', pelicula.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('cargo una película con imdb id: {string}, título: {string}, género: {string}, año: {string} y director: {string}') do |imdb_id, titulo, genero, anio, director|
  cargar_pelicula(imdb_id:, titulo:, genero:, anio:, director:)
end

Entonces('la película {string} debería quedar registrada con fecha de alta {string}') do |titulo, fecha_alta|
  expect(last_response.status).to eq 201
  pelicula = JSON.parse(last_response.body)
  expect(pelicula['titulo']).to eq titulo
  expect(pelicula['fecha_alta']).to eq fecha_alta
end

Dado('que cargo la película {string}') do |titulo|
  cargar_pelicula(titulo:)
  expect(last_response.status).to eq 201
end

Entonces('las películas {string} y {string} deberían quedar registradas') do |titulo1, titulo2|
  expect(last_response.status).to eq 201
  pelicula = JSON.parse(last_response.body)
  expect(pelicula['titulo']).to eq titulo2

  peliculas = RepositorioContenidos.new.all
  expect(peliculas.map(&:titulo)).to contain_exactly(titulo1, titulo2)
end

Cuando('cargo una película sin imdb id') do
  pelicula = {
    titulo: 'Matrix',
    generos: ['Acción'],
    anio: 1999,
    directores: ['Wachowski']
  }

  post '/peliculas', pelicula.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('cargo una película sin título') do
  pelicula = {
    imdb_id: 'tt0133093',
    generos: ['Acción'],
    anio: 1999,
    directores: ['Wachowski']
  }

  post '/peliculas', pelicula.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('cargo una película sin género') do
  pelicula = {
    imdb_id: 'tt0133093',
    titulo: 'Matrix',
    anio: 1999,
    directores: ['Wachowski']
  }

  post '/peliculas', pelicula.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('cargo una película sin año') do
  pelicula = {
    imdb_id: 'tt0133093',
    titulo: 'Matrix',
    generos: ['Acción'],
    directores: ['Wachowski']
  }

  post '/peliculas', pelicula.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('cargo una película sin director') do
  pelicula = {
    imdb_id: 'tt0133093',
    titulo: 'Matrix',
    generos: ['Acción'],
    anio: 1999
  }

  post '/peliculas', pelicula.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('debería recibir un mensaje de error de alta de película') do
  expect(last_response.status).to eq 400
  error = JSON.parse(last_response.body)
  mensaje_error_esperado = 'Los campos imdb_id, titulo, generos, anio y directores son obligatorios'
  expect(error['error']).to eq mensaje_error_esperado
  expect(RepositorioContenidos.new.all).to be_empty
end

Cuando('cargo una película con título: {string}') do |titulo|
  cargar_pelicula(titulo:)
end

Cuando('cargo una película con género: {string} y {string} y directores {string} y {string}') do |genero1, genero2, director1, director2|
  pelicula = {
    imdb_id: 'tt0133093',
    titulo: 'Matrix',
    generos: [genero1, genero2],
    anio: 1999,
    directores: [director1, director2]
  }

  post '/peliculas', pelicula.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('la película debería quedar registrada con los géneros {string} y {string} y los directores {string} y {string}') do |genero1, genero2, director1, director2|
  expect(last_response.status).to eq 201
  pelicula = JSON.parse(last_response.body)
  expect(pelicula['generos']).to contain_exactly(genero1, genero2)
  expect(pelicula['directores']).to contain_exactly(director1, director2)

  peliculas = RepositorioContenidos.new.all
  expect(peliculas.size).to eq 1
  expect(peliculas.first.generos).to contain_exactly(genero1, genero2)
  expect(peliculas.first.directores).to contain_exactly(director1, director2)
end

Entonces('debería recibir un mensaje de error de película duplicada') do
  expect(last_response.status).to eq 400
  error = JSON.parse(last_response.body)
  expect(error['error']).to eq 'La película ya se encuentra registrada'

  peliculas = RepositorioContenidos.new.all
  expect(peliculas.size).to eq 1
  expect(peliculas.map(&:imdb_id).count('tt0133093')).to eq 1
end

Entonces('debería recibir un mensaje de error de imdb id ya registrado') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)['error']).to eq(
    'Ya hay un contenido registrado con ese imdb id'
  )
end

Entonces('deberian quedar registradas dos películas con el título {string}') do |titulo|
  expect(last_response.status).to eq 201

  peliculas = RepositorioContenidos.new.all
  peliculas_con_titulo = peliculas.select { |pelicula| pelicula.titulo == titulo }
  expect(peliculas_con_titulo.size).to eq 2
  expect(peliculas_con_titulo.map(&:titulo)).to all(eq(titulo))
end

Cuando('cargo una película con género: {string}') do |genero|
  cargar_pelicula(genero:)
end

Entonces('debería recibir un mensaje de error de genero no configurado en el sistema') do
  expect(last_response.status).to eq 400
  error = JSON.parse(last_response.body)
  expect(error['error']).to eq 'Uno o más géneros no están configurados en el sistema'

  peliculas = RepositorioContenidos.new.all
  expect(peliculas).to be_empty
end

Cuando('cargo las películas {string} y {string} a la vez') do |titulo1, titulo2|
  peliculas = [
    { imdb_id: 'tt0133093', titulo: titulo1, generos: ['Acción'], anio: 1999,
      directores: ['Wachowski'] },
    { imdb_id: 'tt0133094', titulo: titulo2, generos: ['Ciencia ficción'], anio: 2000,
      directores: ['Nolan'] }
  ]
  post '/peliculas', peliculas.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('las películas {string} y {string} deberían quedar registradas a la vez') do |titulo1, titulo2|
  expect(last_response.status).to eq 201

  respuesta = JSON.parse(last_response.body)
  expect(respuesta.size).to eq 2
  expect(respuesta.map { |pelicula| pelicula['titulo'] }).to contain_exactly(titulo1, titulo2)

  peliculas_en_repositorio = RepositorioContenidos.new.all
  titulos_en_repositorio = peliculas_en_repositorio.map(&:titulo)
  expect(titulos_en_repositorio).to contain_exactly(titulo1, titulo2)
end

Cuando('cargo una película con imdb id: {string}') do |imdb_id|
  cargar_pelicula(imdb_id:)
end

Cuando('cargo una película con la lista de géneros vacía') do
  pelicula = { imdb_id: 'tt0133093', titulo: 'Matrix', generos: [], anio: 1999,
               directores: ['Wachowski'] }
  post '/peliculas', pelicula.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('cargo una película con la lista de directores vacía') do
  pelicula = { imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'], anio: 1999,
               directores: [] }
  post '/peliculas', pelicula.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('cargo en un mismo lote la película {string}, una película sin título y la película {string}') do |titulo1, titulo3|
  peliculas = [
    { imdb_id: 'tt0133093', titulo: titulo1, generos: ['Acción'], anio: 1999,
      directores: ['Wachowski'] },
    { imdb_id: 'tt0000001', generos: ['Drama'], anio: 2000,
      directores: ['Otro director'] },
    { imdb_id: 'tt0120338', titulo: titulo3, generos: ['Drama'], anio: 1997,
      directores: ['James Cameron'] }
  ]
  post '/peliculas', peliculas.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('solo las películas {string} y {string} deberían quedar registradas') do |titulo1, titulo3|
  guardadas = RepositorioContenidos.new.all
  expect(guardadas.map(&:titulo)).to contain_exactly(titulo1, titulo3)
end

Entonces('debería informarse un error para la segunda película del lote') do
  expect(last_response.status).to eq 200

  respuesta = JSON.parse(last_response.body)
  expect(respuesta.size).to eq 3
  expect(respuesta[0]['titulo']).to eq 'Matrix'
  expect(respuesta[1]).to eq(
    'error' => 'Los campos imdb_id, titulo, generos, anio y directores son obligatorios'
  )
  expect(respuesta[2]['titulo']).to eq 'Titanic'
end

def cargar_pelicula_con(campos)
  pelicula = { imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'], anio: 1999,
               directores: ['Wachowski'] }.merge(campos)
  post '/peliculas', pelicula.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('cargo una película con el año en texto {string}') do |anio|
  cargar_pelicula_con(anio:)
end

Entonces('debería recibir un mensaje de error de año que no es un número') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)).to eq('error' => 'El año tiene que ser un número')
end

Cuando('cargo una película con los géneros como texto {string}') do |generos|
  cargar_pelicula_con(generos:)
end

Entonces('debería recibir un mensaje de error de géneros que no son una lista') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)).to eq('error' => 'Los géneros tienen que ser una lista')
end

Cuando('cargo una película con los directores como texto {string}') do |directores|
  cargar_pelicula_con(directores:)
end

Entonces('debería recibir un mensaje de error de directores que no son una lista') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)).to eq('error' => 'Los directores tienen que ser una lista')
end
