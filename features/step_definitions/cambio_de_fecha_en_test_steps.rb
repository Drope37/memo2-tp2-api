Cuando('fijo la fecha en {string}') do |fecha|
  put('/fecha', { fecha: fecha }.to_json { 'CONTENT_TYPE' => 'application/json' })
end

Entonces('la fecha de la API debería ser {string}') do |fecha|
  get '/fecha'
  expect(last_response.status).to eq(200)
  expect(JSON.parse(last_response.body)['fecha']).to eq(fecha)
end

Cuando('consulto la fecha de la API') do
  get '/fecha'
end

Cuando('vuelvo a la fecha real') do
  delete '/fecha'
end
