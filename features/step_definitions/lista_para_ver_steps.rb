Cuando('elijo agregar {string} a la lista para ver de la cuenta de Telegram {string}') do |titulo, telegram_id|
  post '/lista-para-ver', { telegram_id: telegram_id.to_i, imdb_ids: [imdb_ids.fetch(titulo)] }.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('la lista para ver de la cuenta de Telegram {string} debería tener {string}') do |telegram_id, titulo|
  get '/lista-para-ver', { telegram_id: }
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body).map { |contenido| contenido['titulo'] }).to include(titulo)
end

Cuando('elijo agregar {string} y {string} a la lista para ver de la cuenta de Telegram {string}') do |un_titulo, otro_titulo, telegram_id|
  imdb_ids_elegidos = [imdb_ids.fetch(un_titulo), imdb_ids.fetch(otro_titulo)]
  post '/lista-para-ver', { telegram_id: telegram_id.to_i, imdb_ids: imdb_ids_elegidos }.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('la lista para ver de la cuenta de Telegram {string} debería tener {string} y {string}') do |telegram_id, un_titulo, otro_titulo|
  get '/lista-para-ver', { telegram_id: }
  expect(last_response.status).to eq 200
  titulos = JSON.parse(last_response.body).map { |contenido| contenido['titulo'] }
  expect(titulos).to contain_exactly(un_titulo, otro_titulo)
end
