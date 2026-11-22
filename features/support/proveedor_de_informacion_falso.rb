class ProveedorDeInformacionFalso
  def initialize
    @informacion = {}
  end

  def agregar(imdb_id, informacion)
    @informacion[imdb_id] = informacion
  end

  def informacion_de(imdb_id)
    InformacionDeContenido.new(**@informacion.fetch(imdb_id) { raise InformacionNoEncontradaError })
  end
end

Before do
  Sinatra::Application.set :proveedor_de_informacion, ProveedorDeInformacionFalso.new
end
