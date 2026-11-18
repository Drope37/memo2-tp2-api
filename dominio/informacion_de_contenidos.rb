require_relative '../errors/errors'

class InformacionDeContenidos
  def initialize(repositorios, proveedor_de_informacion)
    @repositorio_contenidos = repositorios.contenidos
    @proveedor_de_informacion = proveedor_de_informacion
  end

  def de_titulo(titulo)
    contenido = @repositorio_contenidos.buscar_por_titulo(titulo).first
    raise ContenidoInexistenteError if contenido.nil?

    @proveedor_de_informacion.informacion_de(contenido.imdb_id)
  end
end
