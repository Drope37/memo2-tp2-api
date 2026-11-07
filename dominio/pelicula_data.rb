require_relative '../errors/errors'

class PeliculaData
  attr_reader :imdb_id, :titulo, :generos, :anio, :directores

  def initialize(imdb_id:, titulo:, generos:, anio:, directores:)
    validar_campos(imdb_id, titulo, generos, anio, directores)

    @imdb_id = imdb_id
    @titulo = titulo
    @generos = generos
    @anio = anio
    @directores = directores
  end

  private

  def validar_campos(imdb_id, titulo, generos, anio, directores)
    titulo_invalido = titulo.nil? || titulo.strip.empty?
    return unless imdb_id.nil? || titulo_invalido || generos.nil? || anio.nil? || directores.nil?

    raise DatosFaltantesPeliculaError
  end
end
