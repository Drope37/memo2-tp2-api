require_relative 'opinion'

class RecomendacionPorGenero
  CANTIDAD_A_RECOMENDAR = 2
  PUNTOS_POR_OPINION = {
    Opinion::SUPER_LIKE => 2, Opinion::LIKE => 1, Opinion::DISLIKE => -1
  }.freeze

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
    opiniones_de(contenido).sum { |opinion| PUNTOS_POR_OPINION.fetch(opinion.opinion, 0) }
  end

  def opiniones_de(contenido)
    @opiniones.select { |opinion| opinion.imdb_id == contenido.imdb_id }
  end
end
