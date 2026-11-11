require 'date'

def cargar_serie(imdb_id:, titulo:, genero:, anio:, director:)
  serie = {
    imdb_id: imdb_id,
    titulo: titulo,
    generos: [genero],
    anio: anio.to_i,
    directores: [director]
  }

  post '/series', serie.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('cargo una serie con imdb id: {string}, título: {string}, género: {string}, año: {string} y director: {string}') do |imdb_id, titulo, genero, anio, director|
  cargar_serie(imdb_id:, titulo:, genero:, anio:, director:)
end

Entonces('la serie {string} debería quedar registrada con fecha de alta {string}') do |titulo, fecha_alta|
  expect(last_response.status).to eq 201

  serie = JSON.parse(last_response.body)
  expect(serie['titulo']).to eq titulo
  expect(serie['fecha_alta']).to eq fecha_alta

  guardadas = RepositorioContenidos.new.all
  expect(guardadas.size).to eq 1
  expect(guardadas.first.titulo).to eq titulo
  expect(guardadas.first.fecha_alta).to eq Date.parse(fecha_alta)
end
