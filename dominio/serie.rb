require_relative 'contenido_con_capitulos'

class Serie < ContenidoConCapitulos
  def agregar_capitulo(capitulo)
    duplicado = @capitulos.any? do |existente|
      existente.imdb_id == capitulo.imdb_id ||
        (existente.numero == capitulo.numero && existente.temporada == capitulo.temporada)
    end
    raise CapituloYaRegistradoError if duplicado

    capitulos_temporada = @capitulos.select { |c| c.temporada == capitulo.temporada }
    siguiente_numero = capitulos_temporada.empty? ? 1 : capitulos_temporada.last.numero + 1
    raise CapituloFueraDeOrdenError unless siguiente_numero == capitulo.numero

    super
  end
end
