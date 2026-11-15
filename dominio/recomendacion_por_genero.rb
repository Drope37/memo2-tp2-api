require_relative 'opinion'

class RecomendacionPorGenero
  CANTIDAD_A_RECOMENDAR = 2

  def initialize(contenidos:, opiniones:)
    @contenidos = contenidos
    @opiniones = opiniones
  end

  def contenidos_recomendados
    @contenidos.sort_by { |contenido| -super_likes_de(contenido) }.first(CANTIDAD_A_RECOMENDAR)
  end

  private

  def super_likes_de(contenido)
    @opiniones.count do |opinion|
      opinion.imdb_id == contenido.imdb_id && opinion.opinion == Opinion::SUPER_LIKE
    end
  end
end
