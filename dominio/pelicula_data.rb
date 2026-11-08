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
    return unless texto_vacio?(imdb_id) || texto_vacio?(titulo) || lista_vacia?(generos) ||
                  anio.nil? || lista_vacia?(directores)

    raise DatosFaltantesPeliculaError
  end

  def texto_vacio?(texto)
    texto.nil? || texto.strip.empty?
  end

  def lista_vacia?(lista)
    lista.nil? || lista.empty?
  end
end
