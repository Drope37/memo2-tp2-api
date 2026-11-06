Dado('que los géneros configurados son {string}, {string}, {string} y {string}') do |*generos|
  Sinatra::Application.set :generos, generos
end

Dado('que hoy es {string}') do |fecha|
  Sinatra::Application.set :proveedor_de_fecha, ProveedorDeFechaFija.new(Date.parse(fecha))
end

Cuando('cargo una película con imdb id: {string}, título: {string}, género: {string}, año: {string} y director: {string}') do |imdb_id, titulo, genero, anio, director|
  pelicula = { imdb_id:, titulo:, generos: [genero], anio: anio.to_i, directores: [director] }
  post '/peliculas', pelicula.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('la película {string} debería quedar registrada con fecha de alta {string}') do |titulo, fecha_alta|
  expect(last_response.status).to eq 201
  pelicula = JSON.parse(last_response.body)
  expect(pelicula['titulo']).to eq titulo
  expect(pelicula['fecha_alta']).to eq fecha_alta
end
