class Pelicula
  attr_reader :imdb_id, :titulo, :generos, :anio, :directores, :fecha_alta

  def initialize(pelicula_data:)
    @pelicula_data = pelicula_data
  end
end
