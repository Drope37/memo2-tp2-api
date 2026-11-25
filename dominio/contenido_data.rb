require_relative '../errors/errors'

class ContenidoData
  attr_reader :imdb_id, :titulo, :generos, :anio, :directores

  def initialize(imdb_id:, titulo:, generos:, anio:, directores:)
    validar_campos(imdb_id, titulo, generos, anio, directores)
    validar_tipos(anio, generos, directores)

    @imdb_id = imdb_id
    @titulo = titulo
    @generos = generos
    @anio = anio
    @directores = directores
  end

  def con_cambios(cambios)
    self.class.new(
      imdb_id: cambios.fetch(:imdb_id, imdb_id),
      titulo: cambios.fetch(:titulo, titulo),
      generos: cambios.fetch(:generos, generos),
      anio: cambios.fetch(:anio, anio),
      directores: cambios.fetch(:directores, directores)
    )
  end

  private

  def validar_campos(imdb_id, titulo, generos, anio, directores)
    return unless texto_vacio?(imdb_id) || texto_vacio?(titulo) ||
                  lista_vacia?(generos) || anio.nil? || lista_vacia?(directores)

    raise DatosFaltantesError
  end

  def validar_tipos(anio, generos, directores)
    raise AnioInvalidoError unless anio.is_a?(Integer)
    raise GenerosInvalidosError unless generos.is_a?(Array)
    raise DirectoresInvalidosError unless directores.is_a?(Array)
  end

  def texto_vacio?(texto)
    texto.nil? || texto.strip.empty?
  end

  def lista_vacia?(lista)
    lista.nil? || lista.empty?
  end
end
