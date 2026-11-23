class SelectorDeRecomendaciones
  CANTIDAD_A_RECOMENDAR = 2

  def initialize(contenidos:, imdb_ids_vistos:)
    @contenidos = contenidos
    @imdb_ids_vistos = imdb_ids_vistos
  end

  def seleccionar
    no_vistos.sort_by do |contenido|
      puntaje = yield contenido
      [-puntaje, -contenido.fecha_alta.jd]
    end.first(CANTIDAD_A_RECOMENDAR)
  end

  private

  def no_vistos
    @contenidos.reject { |contenido| contenido.imdb_ids.intersect?(@imdb_ids_vistos) }
  end
end
