class RecomendacionPorGenero
  CANTIDAD_A_RECOMENDAR = 2

  def initialize(contenidos:, opiniones:, imdb_ids_vistos: [])
    @contenidos = contenidos
    @opiniones = opiniones
    @imdb_ids_vistos = imdb_ids_vistos
  end

  def contenidos_recomendados
    no_vistos.sort_by do |contenido|
      [-puntaje_de(contenido), -contenido.fecha_alta.jd]
    end.first(CANTIDAD_A_RECOMENDAR)
  end

  private

  def no_vistos
    @contenidos.reject { |contenido| contenido.imdb_ids.intersect?(@imdb_ids_vistos) }
  end

  def puntaje_de(contenido)
    opiniones_de(contenido).sum { |opinion_sobre_contenido| opinion_sobre_contenido.opinion.puntos }
  end

  def opiniones_de(contenido)
    @opiniones.select { |opinion| opinion.imdb_id == contenido.imdb_id }
  end
end
