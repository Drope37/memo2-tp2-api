require_relative '../errors/errors'

class CapituloData
  attr_reader :imdb_id, :titulo, :anio, :directores

  def initialize(imdb_id:, titulo:, anio:, directores:)
    validar_campos(imdb_id, titulo, anio, directores)

    @imdb_id = imdb_id
    @titulo = titulo
    @anio = anio
    @directores = directores
  end

  def con_cambios(cambios)
    self.class.new(
      imdb_id: cambios.fetch(:imdb_id, imdb_id),
      titulo: cambios.fetch(:titulo, titulo),
      anio: cambios.fetch(:anio, anio),
      directores: cambios.fetch(:directores, directores)
    )
  end

  private

  def validar_campos(imdb_id, titulo, anio, directores)
    return unless texto_vacio?(imdb_id) || texto_vacio?(titulo) ||
                  anio.nil? || directores.nil? || directores.empty?

    raise DatosFaltantesCapituloError
  end

  def texto_vacio?(texto)
    texto.nil? || texto.strip.empty?
  end
end
