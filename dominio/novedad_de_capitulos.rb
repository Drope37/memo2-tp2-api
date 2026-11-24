NovedadDeCapitulos = Data.define(:contenido, :temporada) do
  def titulo = contenido.titulo

  def generos = contenido.generos

  def fecha_alta = contenido.fecha_del_ultimo_capitulo_de(temporada)
end
