require_relative '../errors/errors'

class PeliculaData
  attr_reader :imdb_id, :titulo, :generos, :anio, :directores

  def initialize(imdb_id:, titulo:, generos:, anio:, directores:)
    raise DatosFaltantesPeliculaError if imdb_id.nil? || titulo.nil? || generos.nil? || anio.nil?

    @imdb_id = imdb_id
    @titulo = titulo
    @generos = generos
    @anio = anio
    @directores = directores
  end
end
