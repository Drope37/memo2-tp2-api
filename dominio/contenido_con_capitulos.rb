require_relative 'contenido'

class ContenidoConCapitulos < Contenido
  attr_reader :capitulos

  def initialize(contenido_data:, fecha_alta:, id: nil, capitulos: [])
    super(contenido_data:, fecha_alta:, id:)
    @capitulos = capitulos
  end

  def agregar_capitulo(capitulo)
    @capitulos << capitulo
  end
end
