require_relative 'opinion'

class RecomendacionPorGenero
  CANTIDAD_A_RECOMENDAR = 2

  def initialize(contenidos:, opiniones:, imdb_ids_vistos: [])
    @contenidos = contenidos
    @opiniones = opiniones
    @imdb_ids_vistos = imdb_ids_vistos
  end

  def contenidos_recomendados
    no_vistos.sort_by { |contenido| -super_likes_de(contenido) }.first(CANTIDAD_A_RECOMENDAR)
  end

  private

  def no_vistos
    @contenidos.reject { |contenido| @imdb_ids_vistos.include?(contenido.imdb_id) }
  end

  def super_likes_de(contenido)
    @opiniones.count do |opinion|
      opinion.imdb_id == contenido.imdb_id && opinion.opinion == Opinion::SUPER_LIKE
    end
  end
end
