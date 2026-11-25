def agregar_a_la_lista_para_ver(telegram_id, titulos)
  post '/lista-para-ver', { telegram_id: telegram_id.to_i, imdb_ids: titulos.map { |titulo| imdb_ids.fetch(titulo) } }.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Dado('que la lista para ver de la cuenta de Telegram {string} tiene {string}') do |telegram_id, titulo|
  agregar_a_la_lista_para_ver(telegram_id, [titulo])
  expect(last_response.status).to eq 201
end

Dado('que la lista para ver de la cuenta de Telegram {string} tiene {string} y {string}') do |telegram_id, un_titulo, otro_titulo|
  agregar_a_la_lista_para_ver(telegram_id, [un_titulo, otro_titulo])
  expect(last_response.status).to eq 201
end

Cuando('elijo agregar {string} a la lista para ver de la cuenta de Telegram {string}') do |titulo, telegram_id|
  agregar_a_la_lista_para_ver(telegram_id, [titulo])
end

Cuando('elijo agregar {string} y {string} a la lista para ver de la cuenta de Telegram {string}') do |un_titulo, otro_titulo, telegram_id|
  agregar_a_la_lista_para_ver(telegram_id, [un_titulo, otro_titulo])
end

Cuando('consulto la lista para ver de la cuenta de Telegram {string}') do |telegram_id|
  get '/lista-para-ver', { telegram_id: }
end

Entonces('la lista para ver de la cuenta de Telegram {string} debería tener {string}') do |telegram_id, titulo|
  get '/lista-para-ver', { telegram_id: }
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body).map { |contenido| contenido['titulo'] }).to include(titulo)
end

Entonces('la lista para ver de la cuenta de Telegram {string} debería tener {string} y {string}') do |telegram_id, un_titulo, otro_titulo|
  get '/lista-para-ver', { telegram_id: }
  expect(last_response.status).to eq 200
  titulos = JSON.parse(last_response.body).map { |contenido| contenido['titulo'] }
  expect(titulos).to contain_exactly(un_titulo, otro_titulo)
end

Entonces('debería recibir una lista para ver vacía') do
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to eq []
end

Entonces('debería recibir un mensaje de error de contenido ya agregado a la lista') do
  expect(last_response.status).to eq 409
  expect(JSON.parse(last_response.body))
    .to eq('error' => 'El contenido ya está en la lista para ver')
end

Cuando('pido agregar {string} a la lista para ver de la cuenta de Telegram {string}') do |titulo, telegram_id|
  post '/lista-para-ver', { telegram_id: telegram_id.to_i, titulo: }.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('elijo agregar la película {string} de {string} a la lista para ver de la cuenta de Telegram {string}') do |titulo, anio, telegram_id|
  agregar_a_la_lista_para_ver(telegram_id, ["#{titulo} (#{anio})"])
end

Entonces('la lista para ver de la cuenta de Telegram {string} debería tener la película {string} de {string}') do |telegram_id, titulo, anio|
  get '/lista-para-ver', { telegram_id: }
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to eq [opcion_de_pelicula(titulo, anio)]
end

Entonces('debería recibir que se agregó {string} y que {string} ya estaba en la lista') do |agregado, repetido|
  expect(last_response.status).to eq 201
  respuesta = JSON.parse(last_response.body)
  expect(respuesta['agregados'].map { |contenido| contenido['titulo'] }).to eq [agregado]
  expect(respuesta['ya_en_la_lista'].map { |contenido| contenido['titulo'] }).to eq [repetido]
end

Cuando('quito {string} de la lista para ver de la cuenta de Telegram {string}') do |titulo, telegram_id|
  delete "/lista-para-ver?#{URI.encode_www_form(telegram_id:, titulo:)}"
end

Entonces('la lista para ver de la cuenta de Telegram {string} debería tener solo {string}') do |telegram_id, titulo|
  get '/lista-para-ver', { telegram_id: }
  expect(last_response.status).to eq 200
  titulos = JSON.parse(last_response.body).map { |contenido| contenido['titulo'] }
  expect(titulos).to contain_exactly(titulo)
end

Entonces('la lista para ver de la cuenta de Telegram {string} debería quedar vacía') do |telegram_id|
  get '/lista-para-ver', { telegram_id: }
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to eq []
end

Entonces('debería recibir un mensaje de error de contenido que no está en la lista') do
  expect(last_response.status).to eq 404
  expect(JSON.parse(last_response.body))
    .to eq('error' => 'El contenido no está en la lista para ver')
end

Cuando('elijo quitar la película {string} de {string} de la lista para ver de la cuenta de Telegram {string}') do |titulo, anio, telegram_id|
  imdb_id = imdb_ids.fetch("#{titulo} (#{anio})")
  delete "/lista-para-ver/#{imdb_id}?#{URI.encode_www_form(telegram_id:)}"
end
