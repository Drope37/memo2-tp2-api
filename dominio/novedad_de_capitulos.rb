NovedadDeCapitulos = Data.define(:contenido, :temporada) do
  def titulo = contenido.titulo

  def generos = contenido.generos
end
