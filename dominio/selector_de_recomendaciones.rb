class SelectorDeRecomendaciones
  CANTIDAD_A_RECOMENDAR = 2

  def initialize(contenidos:, imdb_ids_vistos:, imdb_ids_en_lista: [])
    @contenidos = contenidos
    @imdb_ids_vistos = imdb_ids_vistos
    @imdb_ids_en_lista = imdb_ids_en_lista
  end

  def seleccionar
    candidatos.sort_by do |contenido|
      puntaje = yield contenido
      [-puntaje, -contenido.fecha_alta.jd]
    end.first(CANTIDAD_A_RECOMENDAR)
  end

  private

  def candidatos
    @contenidos.reject { |contenido| visto?(contenido) || en_la_lista?(contenido) }
  end

  def visto?(contenido) = contenido.imdb_ids.intersect?(@imdb_ids_vistos)

  def en_la_lista?(contenido) = @imdb_ids_en_lista.include?(contenido.imdb_id)
end
