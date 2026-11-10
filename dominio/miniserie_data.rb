class MiniserieData
  attr_reader :imdb_id, :titulo, :generos, :anio, :directores

  def initialize(imdb_id:, titulo:, generos:, anio:, directores:)
    @imdb_id = imdb_id
    @titulo = titulo
    @generos = generos
    @anio = anio
    @directores = directores
  end
end
