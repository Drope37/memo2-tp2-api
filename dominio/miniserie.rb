require_relative 'contenido'
require_relative '../errors/errors'

class Miniserie < Contenido
  attr_reader :capitulos

  def initialize(contenido_data:, fecha_alta:, id: nil, capitulos: [])
    super(contenido_data:, fecha_alta:, id:)
    @capitulos = capitulos
  end

  def agregar_capitulo(capitulo)
    raise CapituloYaRegistradoError if @capitulos.any? { |c| c.imdb_id == capitulo.imdb_id }

    @capitulos << capitulo
  end
end
