class ProveedorDeInformacionFalso
  def initialize
    @informacion = {}
  end

  def agregar(imdb_id, informacion)
    @informacion[imdb_id] = informacion
  end
end

Before do
  Sinatra::Application.set :proveedor_de_informacion, ProveedorDeInformacionFalso.new
end
