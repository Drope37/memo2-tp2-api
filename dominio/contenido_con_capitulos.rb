require_relative 'contenido'
require_relative '../errors/errors'

class ContenidoConCapitulos < Contenido
  attr_reader :capitulos

  def initialize(contenido_data:, fecha_alta:, id: nil, capitulos: [])
    super(contenido_data:, fecha_alta:, id:)
    @capitulos = capitulos
  end

  def visualizable? = false

  def imdb_ids
    [imdb_id] + @capitulos.map(&:imdb_id)
  end

  def agregar_capitulo(capitulo)
    raise CapituloYaRegistradoError if duplicado?(capitulo)
    raise CapituloFueraDeOrdenError unless capitulo.numero == siguiente_numero_para(capitulo)

    @capitulos << capitulo
  end

  private

  def capitulos_comparables(_capitulo)
    raise ComparacionDeCapitulosNoDefinidaError
  end

  def duplicado?(capitulo)
    @capitulos.any? { |c| c.imdb_id == capitulo.imdb_id } ||
      capitulos_comparables(capitulo).any? { |c| c.numero == capitulo.numero }
  end

  def siguiente_numero_para(capitulo)
    (capitulos_comparables(capitulo).map(&:numero).max || 0) + 1
  end
end
