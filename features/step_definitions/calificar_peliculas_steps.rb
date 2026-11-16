def pendientes_de(telegram_id, imdb_id)
  usuario = RepositorioUsuarios.new.buscar_por_telegram_id(telegram_id.to_i)
  RepositorioCalificacionesPendientes.new.cantidad(usuario_id: usuario.id, imdb_id:)
end

Cuando('Netflix informa que {string} vio {string}') do |email, titulo|
  informar_visualizacion(email, imdb_ids.fetch(titulo))
end

Entonces('la cuenta de Telegram {string} debería tener pendiente calificar {string}') do |telegram_id, titulo|
  expect(pendientes_de(telegram_id, imdb_ids.fetch(titulo))).to eq 1
end
