require_relative '../errors/errors'
require_relative 'padron_de_usuarios'

class InformacionDeContenidos
  def initialize(repositorios, proveedor_de_informacion)
    @repositorio_contenidos = repositorios.contenidos
    @padron = PadronDeUsuarios.new(repositorios.usuarios)
    @proveedor_de_informacion = proveedor_de_informacion
  end

  def de_titulo(titulo, telegram_id:)
    @padron.registrado_de_telegram(telegram_id)

    contenido = @repositorio_contenidos.buscar_por_titulo(titulo).first
    raise ContenidoInexistenteError if contenido.nil?

    @proveedor_de_informacion.informacion_de(contenido.imdb_id)
  end
end
