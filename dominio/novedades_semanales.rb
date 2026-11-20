class NovedadesSemanales
  DIAS = 7

  def initialize(repositorio_contenidos, proveedor_de_fecha)
    @repositorio_contenidos = repositorio_contenidos
    @proveedor_de_fecha = proveedor_de_fecha
  end

  def contenidos
    desde = @proveedor_de_fecha.fecha_actual - DIAS
    @repositorio_contenidos.contenidos_cargados_desde(desde)
  end
end
