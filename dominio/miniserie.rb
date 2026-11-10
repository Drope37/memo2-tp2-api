require_relative 'contenido'
require_relative '../errors/errors'

class Miniserie < Contenido
  attr_reader :capitulos

  def initialize(contenido_data:, fecha_alta:, id: nil, capitulos: [])
    super(contenido_data:, fecha_alta:, id:)
    @capitulos = capitulos
  end

  def agregar_capitulo(capitulo)
    duplicado = @capitulos.any? do |existente|
      existente.imdb_id == capitulo.imdb_id || existente.numero == capitulo.numero
    end
    raise CapituloYaRegistradoError if duplicado

    siguiente_numero = @capitulos.empty? ? 1 : @capitulos.last.numero + 1
    raise CapituloFueraDeOrdenError unless siguiente_numero == capitulo.numero

    @capitulos << capitulo
  end
end
