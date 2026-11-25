require_relative 'selector_de_recomendaciones'

class RecomendacionPorGenero
  def initialize(contenidos:, opiniones:, imdb_ids_vistos: [], imdb_ids_en_lista: [])
    @opiniones = opiniones
    @selector = SelectorDeRecomendaciones.new(contenidos:, imdb_ids_vistos:, imdb_ids_en_lista:)
  end

  def contenidos_recomendados
    @selector.seleccionar { |contenido| puntaje_de(contenido) }
  end

  private

  def puntaje_de(contenido)
    opiniones_de(contenido).sum { |opinion_sobre_contenido| opinion_sobre_contenido.opinion.puntos }
  end

  def opiniones_de(contenido)
    @opiniones.select { |opinion| opinion.imdb_id == contenido.imdb_id }
  end
end
