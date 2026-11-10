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
