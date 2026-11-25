Cuando('cargo una película con un cuerpo que no es un JSON válido') do
  post '/peliculas', '{"titulo": "Matrix", ', { 'CONTENT_TYPE' => 'application/json' }
end

Cuando('cargo una película sin cuerpo') do
  post '/peliculas', '', { 'CONTENT_TYPE' => 'application/json' }
end

Entonces('debería recibir un mensaje de error de JSON inválido') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body))
    .to eq('error' => 'El cuerpo del pedido no es un JSON válido')
end
