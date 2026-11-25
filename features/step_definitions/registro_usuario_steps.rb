Dado('que la cuenta de Telegram {string} no está registrada') do |_telegram_id|
  # Cada escenario arranca sin usuarios: el After de env.rb vacía la tabla.
end

Cuando('me registro desde la cuenta de Telegram {string} con el mail {string}') do |telegram_id, email|
  usuario = { telegram_id: telegram_id.to_i, email: }
  post '/usuarios', usuario.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('la cuenta de Telegram {string} debería quedar vinculada al mail {string}') do |telegram_id, email|
  get '/usuarios', { telegram_id: }
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body).map { |usuario| usuario['email'] }).to eq [email]
end

Dado('que la cuenta de Telegram {string} está registrada con el mail {string}') do |telegram_id, email|
  usuario = { telegram_id: telegram_id.to_i, email: }
  post '/usuarios', usuario.to_json, { 'CONTENT_TYPE' => 'application/json' }
  expect(last_response.status).to eq 201
end

Entonces('debería recibir un mensaje de error de cuenta ya registrada') do
  expect(last_response.status).to eq 409
  expect(JSON.parse(last_response.body)['error']).to eq 'La cuenta de Telegram ya está registrada'
end

Cuando('me registro desde la cuenta de Telegram {string} sin mail') do |telegram_id|
  usuario = { telegram_id: telegram_id.to_i }
  post '/usuarios', usuario.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('debería recibir un mensaje de error de mail requerido') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)['error']).to eq 'El mail es obligatorio'
end

Entonces('la cuenta de Telegram {string} no debería quedar registrada') do |telegram_id|
  get '/usuarios', { telegram_id: }
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to be_empty
end

Cuando('me registro sin cuenta de Telegram con el mail {string}') do |email|
  usuario = { email: }
  post '/usuarios', usuario.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('debería recibir un mensaje de error de cuenta requerida') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)['error']).to eq 'La cuenta de Telegram es obligatoria'
end

Entonces('debería recibir un mensaje de error de mail inválido') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)['error']).to eq 'El mail no tiene un formato válido'
end

Entonces('debería recibir un mensaje de error de mail ya registrado') do
  expect(last_response.status).to eq 409
  expect(JSON.parse(last_response.body)['error']).to eq 'El mail ya está registrado'
end

Cuando('me registro con la cuenta de Telegram en texto {string} y el mail {string}') do |telegram_id, email|
  post '/usuarios', { telegram_id:, email: }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('debería recibir un mensaje de error de cuenta de Telegram que no es un número') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body))
    .to eq('error' => 'La cuenta de Telegram tiene que ser un número')
end
