require_relative '../errors/errors'

class PeliculaData
  attr_reader :imdb_id, :titulo, :generos, :anio, :directores

  def initialize(imdb_id:, titulo:, generos:, anio:, directores:)
    if imdb_id.nil? || titulo.nil? || generos.nil? || anio.nil? || directores.nil?
      raise DatosFaltantesPeliculaError
    end

    @imdb_id = imdb_id
    @titulo = titulo
    @generos = generos
    @anio = anio
    @directores = directores
  end
end
