class CapituloData
  attr_reader :imdb_id, :titulo, :anio, :directores

  def initialize(imdb_id:, titulo:, anio:, directores:)
    @imdb_id = imdb_id
    @titulo = titulo
    @anio = anio
    @directores = directores
  end
end
