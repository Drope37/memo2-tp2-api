require_relative 'contenido_con_capitulos'

class Serie < ContenidoConCapitulos
  private

  def capitulos_comparables(capitulo)
    @capitulos.select { |c| c.temporada == capitulo.temporada }
  end
end
