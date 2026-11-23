Dado('que los géneros habilitados son {string}, {string}, {string} y {string}') do |*generos|
  DB[:generos].delete
  repositorio = RepositorioGeneros.new
  generos.each { |nombre| repositorio.save(nombre) }
end

Cuando('habilito el género {string}') do |nombre|
  post '/generos', { nombre: nombre }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('{string} debería aparecer en los géneros habilitados') do |nombre|
  expect(last_response.status).to eq 201
  expect(JSON.parse(last_response.body)).to eq('nombre' => nombre)

  get '/generos'
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to include(nombre)
end

Cuando('habilito un género sin nombre') do
  post '/generos', {}.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('debería recibir un error de nombre de género obligatorio') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)).to eq(
    'error' => 'El nombre del género es obligatorio'
  )
end

Entonces('debería recibir un error de género repetido') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)).to eq(
    'error' => 'El género ya se encuentra registrado'
  )
  expect(RepositorioGeneros.new.habilitados)
    .to contain_exactly('Acción', 'Ciencia ficción', 'Drama', 'Romance')
end

Dado('que habilité el género {string}') do |nombre|
  post '/generos', { nombre: nombre }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq 201
end

Cuando('habilito a la vez los géneros {string} y {string}') do |primero, segundo|
  post '/generos', [{ nombre: primero }, { nombre: segundo }].to_json,
       { 'CONTENT_TYPE' => 'application/json' }
  @respuesta_habilitacion = last_response
end

Entonces('debería recibir la confirmación de {string} y {string} en ese orden') do |primero, segundo|
  expect(@respuesta_habilitacion.status).to eq 201
  expect(JSON.parse(@respuesta_habilitacion.body)).to eq(
    [{ 'nombre' => primero }, { 'nombre' => segundo }]
  )
end

Entonces('{string} y {string} deberían aparecer en los géneros habilitados') do |primero, segundo|
  get '/generos'
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to include(primero, segundo)
end

Cuando('habilito a la vez {string}, un género sin nombre y {string}') do |primero, tercero|
  post '/generos', [{ nombre: primero }, {}, { nombre: tercero }].to_json,
       { 'CONTENT_TYPE' => 'application/json' }
  @respuesta_habilitacion = last_response
end

Entonces('debería recibir la confirmación de {string} y {string} en las posiciones primera y tercera') do |primero, tercero|
  expect(@respuesta_habilitacion.status).to eq 200
  resultados = JSON.parse(@respuesta_habilitacion.body)
  expect(resultados.size).to eq 3
  expect(resultados[0]).to eq('nombre' => primero)
  expect(resultados[2]).to eq('nombre' => tercero)
end

Entonces('debería recibir un error de nombre de género obligatorio para el segundo') do
  expect(JSON.parse(@respuesta_habilitacion.body)[1]).to eq(
    'error' => 'El nombre del género es obligatorio'
  )
end

Entonces('debería recibir la confirmación de {string} para el primero') do |nombre|
  expect(@respuesta_habilitacion.status).to eq 200
  resultados = JSON.parse(@respuesta_habilitacion.body)
  expect(resultados.size).to eq 2
  expect(resultados[0]).to eq('nombre' => nombre)
end

Entonces('debería recibir un error de género repetido para el segundo') do
  expect(JSON.parse(@respuesta_habilitacion.body)[1]).to eq(
    'error' => 'El género ya se encuentra registrado'
  )
end

Entonces('solo {string} debería agregarse a los géneros habilitados') do |nombre|
  get '/generos'
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to contain_exactly(
    'Acción', 'Ciencia ficción', 'Drama', 'Romance', nombre
  )
end

Cuando('deshabilito el género {string}') do |nombre|
  patch "/generos/#{ERB::Util.url_encode(nombre)}", { habilitado: false }.to_json,
        { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('{string} no debería aparecer en los géneros habilitados') do |nombre|
  get '/generos'
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).not_to include(nombre)
end

Dado('que deshabilité el género {string}') do |nombre|
  patch "/generos/#{ERB::Util.url_encode(nombre)}", { habilitado: false }.to_json,
        { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq 200
end

Entonces('no debería recibir un error') do
  expect(last_response.status).to eq 200
end

Entonces('debería recibir un mensaje de error de género inexistente') do
  expect(last_response.status).to eq 404
  expect(JSON.parse(last_response.body)).to eq('error' => 'El género no existe')
end

Entonces('debería recibir un mensaje de error de género con contenidos') do
  expect(last_response.status).to eq 409
  expect(JSON.parse(last_response.body))
    .to eq('error' => 'No se puede deshabilitar un género con contenidos')
end

Entonces('{string} debería seguir apareciendo en los géneros habilitados') do |nombre|
  get '/generos'
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to include(nombre)
end

Cuando('vuelvo a habilitar el género {string}') do |nombre|
  patch "/generos/#{ERB::Util.url_encode(nombre)}", { habilitado: true }.to_json,
        { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('{string} debería volver a aparecer en los géneros habilitados') do |nombre|
  expect(last_response.status).to eq 200

  get '/generos'
  expect(JSON.parse(last_response.body)).to include(nombre)
end

Dado('que volví a habilitar el género {string}') do |nombre|
  patch "/generos/#{ERB::Util.url_encode(nombre)}", { habilitado: true }.to_json,
        { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq 200
end
