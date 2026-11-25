require_relative '../errors/errors'
require_relative 'padron_de_usuarios'
require_relative 'opciones_de_contenido'

class InformacionDeContenidos
  def initialize(repositorios, proveedor_de_informacion)
    @repositorio_contenidos = repositorios.contenidos
    @padron = PadronDeUsuarios.new(repositorios.usuarios)
    @proveedor_de_informacion = proveedor_de_informacion
  end

  def de_titulo(titulo, telegram_id:)
    @padron.registrado_de_telegram(telegram_id)

    contenidos = @repositorio_contenidos.buscar_por_titulo(titulo)
    raise ContenidoInexistenteError if contenidos.empty?
    return OpcionesDeContenido.new(contenidos:) if contenidos.size > 1

    @proveedor_de_informacion.informacion_de(contenidos.first.imdb_id)
  end

  def de_imdb_id(imdb_id, telegram_id:)
    @padron.registrado_de_telegram(telegram_id)
    raise ContenidoInexistenteError if @repositorio_contenidos.buscar_por_imdb_id(imdb_id).nil?

    @proveedor_de_informacion.informacion_de(imdb_id)
  end
end
