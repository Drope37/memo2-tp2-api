require_relative 'usuario'
require_relative 'padron_de_usuarios'
require_relative 'pedidos_de_calificacion'
require_relative '../errors/errors'
require_relative 'opiniones'
require_relative 'informacion_de_contenidos'
require_relative 'registro_de_visualizaciones'
require_relative 'generos'
require_relative 'novedades_semanales'

class FiuFlix
  def initialize(repositorios:, proveedor_de_fecha:, proveedor_de_informacion:)
    @repositorios = repositorios
    @proveedor_de_fecha = proveedor_de_fecha
    @proveedor_de_informacion = proveedor_de_informacion
  end

  def registrar_usuario(telegram_id:, email:)
    padron.registrar(Usuario.new(telegram_id:, email:))
  end

  def usuario_de_telegram(telegram_id)
    @repositorios.usuarios.buscar_por_telegram_id(telegram_id)
  end

  def novedades_semanales(telegram_id)
    padron.registrado_de_telegram(telegram_id)
    NovedadesSemanales.new(@repositorios.contenidos, @proveedor_de_fecha).novedades
  end

  def registrar_visualizacion(email:, imdb_id:)
    registro = RegistroDeVisualizaciones.new(@repositorios, pedidos_de_calificacion, lista_para_ver)
    registro.registrar(email:, imdb_id:)
  end

  def calificar(telegram_id:, imdb_id:, puntaje:)
    usuario = padron.registrado_de_telegram(telegram_id)
    contenido = @repositorios.contenidos.buscar_por_imdb_id(imdb_id)
    raise ContenidoInexistenteError if contenido.nil?

    pedidos_de_calificacion.calificar(usuario, contenido, puntaje)
  end

  def pendientes_sin_preguntar = pedidos_de_calificacion.sin_preguntar

  def marcar_pendiente_como_preguntada(id) = pedidos_de_calificacion.marcar_como_preguntada(id)

  def opinion_sobre_contenido(email:, imdb_id:)
    opiniones.sobre_contenido(padron.registrado_de_mail(email), imdb_id)
  end

  def opiniones_de_los_usuarios_sobre(imdb_id) = opiniones.de_los_usuarios_sobre(imdb_id)

  def recomendacion(telegram_id:, genero: nil)
    return recomendacion_por_genero(telegram_id:, genero:) if genero

    opiniones.recomendacion_cruzada(padron.registrado_de_telegram(telegram_id))
  end

  def informacion_de_contenido(titulo:, telegram_id:)
    informacion_de_contenidos.de_titulo(titulo, telegram_id:)
  end

  def informacion_de_contenido_elegido(imdb_id:, telegram_id:)
    informacion_de_contenidos.de_imdb_id(imdb_id, telegram_id:)
  end

  def agregar_a_lista_para_ver(telegram_id:, imdb_ids:)
    lista_para_ver.agregar(telegram_id:, imdb_ids:)
  end

  def lista_para_ver_de(telegram_id:) = lista_para_ver.contenidos(telegram_id:)

  def agregar_a_lista_para_ver_por_titulo(telegram_id:, titulo:)
    lista_para_ver.agregar_por_titulo(telegram_id:, titulo:)
  end

  def quitar_de_lista_para_ver_por_titulo(telegram_id:, titulo:)
    lista_para_ver.quitar_por_titulo(telegram_id:, titulo:)
  end

  def quitar_de_lista_para_ver(telegram_id:, imdb_id:)
    lista_para_ver.quitar(telegram_id:, imdb_id:)
  end

  private

  def recomendacion_por_genero(telegram_id:, genero:)
    usuario = padron.registrado_de_telegram(telegram_id)
    opiniones.recomendacion_por_genero(usuario, generos.configurado(genero))
  end

  def generos = Generos.new(@repositorios.generos, @repositorios.contenidos)

  def lista_para_ver = ListaParaVer.new(@repositorios)

  def pedidos_de_calificacion
    PedidosDeCalificacion.new(
      calificaciones_pendientes: @repositorios.calificaciones_pendientes,
      calificaciones: @repositorios.calificaciones,
      visualizaciones: @repositorios.visualizaciones
    )
  end

  def opiniones = Opiniones.new(@repositorios)

  def informacion_de_contenidos
    InformacionDeContenidos.new(@repositorios, @proveedor_de_informacion)
  end

  def padron = PadronDeUsuarios.new(@repositorios.usuarios)
end
