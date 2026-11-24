require_relative 'novedad_de_capitulos'

class NovedadesSemanales
  DIAS = 7

  def initialize(repositorio_contenidos, proveedor_de_fecha)
    @repositorio_contenidos = repositorio_contenidos
    @proveedor_de_fecha = proveedor_de_fecha
  end

  def novedades
    desde = @proveedor_de_fecha.fecha_actual - DIAS
    (@repositorio_contenidos.contenidos_cargados_desde(desde) + capitulos_nuevos_desde(desde))
      .sort_by(&:fecha_alta).reverse
  end

  private

  def capitulos_nuevos_desde(desde)
    @repositorio_contenidos.con_capitulos_cargados_desde(desde)
                           .reject { |contenido| contenido.cargado_desde?(desde) }
                           .flat_map { |contenido| novedades_de_capitulos_de(contenido, desde) }
  end

  def novedades_de_capitulos_de(contenido, desde)
    contenido.temporadas_con_capitulos_desde(desde).map do |temporada|
      NovedadDeCapitulos.new(contenido:, temporada:)
    end
  end
end
