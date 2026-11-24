TIPOS_DE_CONTENIDO_EN_JSON = { Pelicula => 'pelicula', Serie => 'serie',
                               Miniserie => 'miniserie' }.freeze

def contenido_a_json(contenido)
  {
    id: contenido.id,
    imdb_id: contenido.imdb_id,
    titulo: contenido.titulo,
    generos: contenido.generos,
    anio: contenido.anio,
    directores: contenido.directores,
    fecha_alta: contenido.fecha_alta.iso8601
  }
end

def miniserie_a_json(miniserie)
  contenido_a_json(miniserie).merge(
    capitulos: miniserie.capitulos.map { |capitulo| capitulo_a_json(capitulo) }
  )
end

def serie_a_json(serie)
  contenido_a_json(serie).merge(
    capitulos: serie.capitulos.map { |capitulo| capitulo_de_serie_a_json(capitulo) }
  )
end

def usuario_a_json(usuario)
  { id: usuario.id, telegram_id: usuario.telegram_id, email: usuario.email }
end

def contenido_data_desde(params)
  ContenidoData.new(
    imdb_id: params[:imdb_id],
    titulo: params[:titulo],
    generos: params[:generos],
    anio: params[:anio],
    directores: params[:directores]
  )
end

def capitulo_data_desde(params)
  CapituloData.new(
    imdb_id: params[:imdb_id],
    titulo: params[:titulo],
    anio: params[:anio],
    directores: params[:directores]
  )
end

def capitulo_a_json(capitulo)
  {
    id: capitulo.id,
    imdb_id: capitulo.imdb_id,
    numero: capitulo.numero,
    titulo: capitulo.titulo,
    anio: capitulo.anio,
    directores: capitulo.directores,
    fecha_alta: capitulo.fecha_alta.iso8601
  }
end

def capitulo_de_serie_a_json(capitulo)
  capitulo_a_json(capitulo).merge(temporada: capitulo.temporada)
end

def novedad_a_json(novedad)
  { titulo: novedad.titulo, generos: novedad.generos,
    capitulos_nuevos: novedad.is_a?(NovedadDeCapitulos), temporada: temporada_de_novedad(novedad) }
end

def temporada_de_novedad(novedad)
  novedad.temporada if novedad.is_a?(NovedadDeCapitulos) && novedad.contenido.is_a?(Serie)
end

def recomendacion_a_json(contenido)
  { imdb_id: contenido.imdb_id, titulo: contenido.titulo, generos: contenido.generos }
end

def visualizacion_a_json(email, visualizacion)
  { email:, imdb_id: visualizacion.imdb_id }
end

def calificacion_a_json(telegram_id, calificacion)
  { telegram_id:, imdb_id: calificacion.imdb_id, puntaje: calificacion.puntaje,
    titulo: calificacion.titulo }
end

def calificacion_pendiente_a_json(pendiente)
  { id: pendiente.id, telegram_id: pendiente.usuario.telegram_id, imdb_id: pendiente.imdb_id,
    titulo: pendiente.contenido.titulo }
end

def opinion_sobre_contenido_a_json(email, resultado)
  { email:, imdb_id: resultado.imdb_id, opinion: resultado.opinion.nombre }
end

def informacion_de_contenido_a_json(informacion)
  { titulo: informacion.titulo, anio: informacion.anio, director: informacion.director,
    actores: informacion.actores, sinopsis: informacion.sinopsis,
    puntaje_imdb: informacion.puntaje_imdb, poster: informacion.poster }
end

def opinion_de_usuario_a_json(opinion)
  { email: opinion.email, opinion: opinion.opinion.nombre }
end

def contenido_resumido_a_json(contenido)
  { imdb_id: contenido.imdb_id, tipo: TIPOS_DE_CONTENIDO_EN_JSON.fetch(contenido.class),
    titulo: contenido.titulo, anio: contenido.anio }
end

def opciones_de_contenido_a_json(opciones)
  opciones.contenidos.map { |contenido| contenido_resumido_a_json(contenido) }
end

def lista_para_ver_a_json(contenidos)
  contenidos.map { |contenido| contenido_resumido_a_json(contenido) }
end

def contenidos_agregados_a_json(resultado)
  { agregados: lista_para_ver_a_json(resultado.agregados),
    ya_en_la_lista: lista_para_ver_a_json(resultado.ya_en_la_lista) }
end
