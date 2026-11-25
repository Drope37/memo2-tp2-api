NOTAS_PARA_RECOMENDACION_CRUZADA = {
  'Super Like' => 5,
  'Like' => 3,
  'Dislike' => 1
}.freeze

NOTA_AUXILIAR_POR_HISTORIAL = { [1, 5] => 5, [3, 5, 5] => 3 }.freeze

def completar_notas_cruzadas(notas, email)
  nota_auxiliar = NOTA_AUXILIAR_POR_HISTORIAL[notas.values.sort]
  return notas if nota_auxiliar.nil?

  titulo = "Película auxiliar de #{email}"
  cargar_del_genero('película', titulo, 'Romance', '2026-11-01')
  (@imdb_ids_auxiliares_cruzados ||= []) << imdb_ids.fetch(titulo)
  notas.merge(titulo => nota_auxiliar)
end

def verificar_opiniones_cruzadas(usuario, opiniones_por_titulo)
  calificaciones = RepositorioCalificaciones.new.de_usuario(usuario)
  escala = EscalaDeOpiniones.new(calificaciones)
  opiniones_obtenidas = opiniones_por_titulo.keys.to_h do |titulo|
    calificacion = calificaciones.find { |una| una.titulo == titulo }
    [titulo, escala.opinion_de(calificacion).nombre]
  end
  expect(opiniones_obtenidas).to eq opiniones_por_titulo
end

def cargar_opiniones_cruzadas(email, opiniones_por_titulo)
  usuario = RepositorioUsuarios.new.buscar_por_email(email)
  notas = opiniones_por_titulo.transform_values do |opinion|
    NOTAS_PARA_RECOMENDACION_CRUZADA.fetch(opinion)
  end
  notas = completar_notas_cruzadas(notas, email)

  notas.each { |titulo, nota| calificar_como_votante(usuario, titulo, nota) }
  verificar_opiniones_cruzadas(usuario, opiniones_por_titulo)
end

def preparar_visualizaciones_cruzadas(telegram_id)
  usuario = RepositorioUsuarios.new.buscar_por_telegram_id(telegram_id.to_i)
  return unless usuario

  ids_calificados = RepositorioCalificaciones.new.de_usuario(usuario).map(&:imdb_id)
  (ids_calificados | Array(@imdb_ids_auxiliares_cruzados)).each do |imdb_id|
    informar_visualizacion(usuario.email, imdb_id)
    expect(last_response.status).to eq 201
  end
end

Dado('que las opiniones son:') do |tabla|
  encabezado, *filas = tabla.raw
  titulos = encabezado.drop(1)
  filas.each do |email, *opiniones|
    opiniones_por_titulo = titulos.zip(opiniones).to_h.reject do |_titulo, opinion|
      opinion.to_s.empty?
    end
    cargar_opiniones_cruzadas(email, opiniones_por_titulo)
  end
end

Cuando('pido una recomendación desde la cuenta de Telegram {string}') do |telegram_id|
  preparar_visualizaciones_cruzadas(telegram_id)
  get '/recomendaciones', { telegram_id: }
end
