require_relative 'contenido_con_capitulos'
require_relative '../errors/errors'

class Miniserie < ContenidoConCapitulos
  private

  def capitulos_comparables(_capitulo)
    @capitulos
  end
end
