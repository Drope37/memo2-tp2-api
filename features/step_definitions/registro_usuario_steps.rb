Dado('que la cuenta de Telegram {string} no está registrada') do |_telegram_id|
  # Cada escenario arranca sin usuarios: el After de env.rb vacía la tabla.
end

Cuando('me registro desde la cuenta de Telegram {string} con el mail {string}') do |telegram_id, email|
  usuario = { telegram_id: telegram_id.to_i, email: }
  post '/usuarios', usuario.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('la cuenta de Telegram {string} debería quedar vinculada al mail {string}') do |telegram_id, email|
  get "/usuarios/telegram/#{telegram_id}"
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)['email']).to eq email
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
