class RecomendacionPorGenero
  CANTIDAD_A_RECOMENDAR = 2

  def initialize(contenidos:, opiniones:, imdb_ids_vistos: [], imdb_ids_en_lista: [])
    @contenidos = contenidos
    @opiniones = opiniones
    @imdb_ids_vistos = imdb_ids_vistos
    @imdb_ids_en_lista = imdb_ids_en_lista
  end

  def contenidos_recomendados
    candidatos.sort_by do |contenido|
      [-puntaje_de(contenido), -contenido.fecha_alta.jd]
    end.first(CANTIDAD_A_RECOMENDAR)
  end

  private

  def candidatos
    @contenidos.reject { |contenido| visto?(contenido) || en_la_lista?(contenido) }
  end

  def visto?(contenido) = contenido.imdb_ids.intersect?(@imdb_ids_vistos)

  def en_la_lista?(contenido) = @imdb_ids_en_lista.include?(contenido.imdb_id)

  def puntaje_de(contenido)
    opiniones_de(contenido).sum { |opinion_sobre_contenido| opinion_sobre_contenido.opinion.puntos }
  end

  def opiniones_de(contenido)
    @opiniones.select { |opinion| opinion.imdb_id == contenido.imdb_id }
  end
end
