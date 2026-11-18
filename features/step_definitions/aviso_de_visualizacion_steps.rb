def imdb_ids
  @imdb_ids ||= {}
end

Dado('que está cargada la película {string} con imdb id {string}') do |titulo, imdb_id|
  cargar_pelicula(imdb_id:, titulo:)
  expect(last_response.status).to eq 201
  imdb_ids[titulo] = imdb_id
end

Dado('que está cargada la miniserie {string} con imdb id {string} y su capítulo {int} con imdb id {string}') do |titulo, imdb_id, numero, imdb_id_capitulo|
  cargar_miniserie(imdb_id:, titulo:)
  expect(last_response.status).to eq 201
  capitulo = datos_de_capitulo(numero).merge(imdb_id: imdb_id_capitulo)
  post "/miniseries/#{imdb_id}/capitulos", capitulo.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq 201
  imdb_ids[titulo] = imdb_id
  imdb_ids["capítulo #{numero} de #{titulo}"] = imdb_id_capitulo
end

Dado('que está cargada la miniserie {string} con imdb id {string}') do |titulo, imdb_id|
  cargar_miniserie(imdb_id:, titulo:)
  expect(last_response.status).to eq 201
  imdb_ids[titulo] = imdb_id
end

Dado('que está cargada la serie {string} con imdb id {string}') do |titulo, imdb_id|
  cargar_serie(imdb_id:, titulo:, genero: 'Drama', anio: '2008', director: 'Vince Gilligan')
  expect(last_response.status).to eq 201
  imdb_ids[titulo] = imdb_id
end

def informar_visualizacion(email, imdb_id)
  post '/visualizaciones', { email:, imdb_id: }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

def visualizaciones_de(email, imdb_id)
  usuario = RepositorioUsuarios.new.buscar_por_email(email)
  RepositorioVisualizaciones.new.cantidad(usuario_id: usuario.id, imdb_id:)
end

Cuando('informo que {string} vio {string}') do |email, titulo|
  informar_visualizacion(email, imdb_ids.fetch(titulo))
end

Entonces('{string} debería tener {int} visualización/visualizaciones de {string}') do |email, cantidad, titulo|
  expect(visualizaciones_de(email, imdb_ids.fetch(titulo))).to eq cantidad
end

Dado('que informé que {string} vio {string}') do |email, titulo|
  informar_visualizacion(email, imdb_ids.fetch(titulo))
  expect(last_response.status).to eq 201
end

def imdb_id_del_capitulo(numero, titulo)
  imdb_ids.fetch("capítulo #{numero} de #{titulo}")
end

Cuando('informo que {string} vio el capítulo {int} de {string}') do |email, numero, titulo|
  informar_visualizacion(email, imdb_id_del_capitulo(numero, titulo))
end

Entonces('{string} debería tener {int} visualización del capítulo {int} de {string}') do |email, cantidad, numero, titulo|
  expect(visualizaciones_de(email, imdb_id_del_capitulo(numero, titulo))).to eq cantidad
end

Entonces('debería recibir un mensaje de error de contenido no visualizable') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)['error']).to eq 'Solo se pueden ver películas y capítulos'
end

Cuando('informo que {string} vio el contenido con imdb id {string}') do |email, imdb_id|
  informar_visualizacion(email, imdb_id)
end

Cuando('informo a la vez que {string} vio {string}, el contenido con imdb id {string} y {string}') do |email, titulo1, imdb_id, titulo2|
  visualizaciones = [imdb_ids.fetch(titulo1), imdb_id, imdb_ids.fetch(titulo2)].map do |id|
    { email:, imdb_id: id }
  end
  post '/visualizaciones', visualizaciones.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('debería recibir un mensaje de error de contenido inexistente para la segunda visualización') do
  expect(last_response.status).to eq 200
  resultados = JSON.parse(last_response.body)
  expect(resultados[1]['error']).to eq 'El contenido no existe'
end
