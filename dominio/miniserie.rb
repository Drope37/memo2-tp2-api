require_relative 'contenido_con_capitulos'
require_relative '../errors/errors'

class Miniserie < ContenidoConCapitulos
  def agregar_capitulo(capitulo)
    duplicado = @capitulos.any? do |existente|
      existente.imdb_id == capitulo.imdb_id || existente.numero == capitulo.numero
    end
    raise CapituloYaRegistradoError if duplicado

    siguiente_numero = @capitulos.empty? ? 1 : @capitulos.last.numero + 1
    raise CapituloFueraDeOrdenError unless siguiente_numero == capitulo.numero

    super
  end
end
