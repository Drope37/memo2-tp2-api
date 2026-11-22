class ProveedorDeInformacionFalso
  def initialize
    @informacion = {}
    @responde = true
  end

  def agregar(imdb_id, informacion)
    @informacion[imdb_id] = informacion
  end

  def dejar_de_responder
    @responde = false
  end

  def informacion_de(imdb_id)
    raise ServicioExternoNoDisponibleError unless @responde

    InformacionDeContenido.new(**@informacion.fetch(imdb_id) { raise InformacionNoEncontradaError })
  end
end

Before do
  Sinatra::Application.set :proveedor_de_informacion, ProveedorDeInformacionFalso.new
end
