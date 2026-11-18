require_relative 'pelicula'
require_relative 'miniserie'
require_relative 'serie'
require_relative 'capitulo'
require_relative 'contenido_data'
require_relative 'usuario'
require_relative '../errors/errors'
require_relative 'padron_de_usuarios'
require_relative 'visualizacion'
require_relative 'repositorios'
require_relative 'pedidos_de_calificacion'
require_relative 'catalogo_de_contenidos'
require_relative 'opiniones'
require_relative 'informacion_de_contenidos'

class FiuFlix
  DIAS_DE_NOVEDADES = 7

  def initialize(repositorios:, proveedor_de_fecha:, proveedor_de_informacion:)
    @repositorios = repositorios
    @repositorio_contenidos = repositorios.contenidos
    @repositorio_usuarios = repositorios.usuarios
    @repositorio_visualizaciones = repositorios.visualizaciones
    @repositorio_calificaciones_pendientes = repositorios.calificaciones_pendientes
    @repositorio_calificaciones = repositorios.calificaciones
    @repositorio_generos = repositorios.generos
    @proveedor_de_fecha = proveedor_de_fecha
    @proveedor_de_informacion = proveedor_de_informacion
  end

  def cargar_pelicula(contenido_data)
    catalogo.cargar_pelicula(contenido_data)
  end

  def registrar_usuario(telegram_id:, email:)
    PadronDeUsuarios.new(@repositorio_usuarios).registrar(Usuario.new(telegram_id:, email:))
  end

  def usuario_de_telegram(telegram_id)
    @repositorio_usuarios.buscar_por_telegram_id(telegram_id)
  end

  def novedades_semanales(telegram_id)
    raise CuentaNoRegistradaError if usuario_de_telegram(telegram_id).nil?

    desde = @proveedor_de_fecha.fecha_actual - DIAS_DE_NOVEDADES
    @repositorio_contenidos.contenidos_cargados_desde(desde)
  end

  def cargar_miniserie(contenido_data)
    catalogo.cargar_miniserie(contenido_data)
  end

  def cargar_serie(contenido_data)
    catalogo.cargar_serie(contenido_data)
  end

  def cargar_capitulo_de_miniserie(miniserie_imdb_id, capitulo_data, numero:)
    catalogo.cargar_capitulo_de_miniserie(miniserie_imdb_id, capitulo_data, numero:)
  end

  def cargar_capitulo_de_serie(serie_imdb_id, capitulo_data, numero:, temporada:)
    catalogo.cargar_capitulo_de_serie(serie_imdb_id, capitulo_data, numero:, temporada:)
  end

  def registrar_visualizacion(email:, imdb_id:)
    contenido = @repositorio_contenidos.buscar_por_imdb_id(imdb_id)
    raise ContenidoInexistenteError if contenido.nil?
    raise ContenidoNoVisualizableError unless contenido.visualizable?

    usuario = @repositorio_usuarios.buscar_por_email(email)
    raise MailNoRegistradoError if usuario.nil?

    visualizacion = Visualizacion.new(usuario_id: usuario.id, imdb_id:)
    @repositorio_visualizaciones.save(visualizacion)

    pedidos = pedidos_de_calificacion
    pedidos.al_ver(usuario, contenido)

    if contenido.is_a?(Capitulo)
      pedir_calificacion_de_contenido_con_capitulos(usuario, imdb_id, pedidos)
    end

    visualizacion
  end

  def calificar(telegram_id:, imdb_id:, puntaje:)
    usuario = usuario_de_telegram(telegram_id)
    raise CuentaNoRegistradaError if usuario.nil?

    contenido = @repositorio_contenidos.buscar_por_imdb_id(imdb_id)
    raise ContenidoInexistenteError if contenido.nil?

    pedidos_de_calificacion.calificar(usuario, contenido, puntaje)
  end

  def pendientes_sin_preguntar = pedidos_de_calificacion.sin_preguntar

  def marcar_pendiente_como_preguntada(id) = pedidos_de_calificacion.marcar_como_preguntada(id)

  def opinion_sobre_contenido(email:, imdb_id:)
    opiniones.sobre_contenido(@repositorio_usuarios.buscar_por_email(email), imdb_id)
  end

  def recomendacion_por_genero(telegram_id:, genero:)
    usuario = usuario_de_telegram(telegram_id)
    raise CuentaNoRegistradaError if usuario.nil?

    genero_configurado = generos_habilitados.find do |configurado|
      configurado.casecmp?(genero.to_s)
    end
    raise GeneroNoConfiguradoError if genero_configurado.nil?

    opiniones.recomendacion_por_genero(usuario, genero_configurado)
  end

  def informacion_de_contenido(titulo:,
                               telegram_id:) = informacion_de_contenidos.de_titulo(titulo,
                                                                                   telegram_id:)

  def generos_habilitados = @repositorio_generos.habilitados

  private

  def catalogo
    CatalogoDeContenidos.new(repositorio_contenidos: @repositorio_contenidos,
                             proveedor_de_fecha: @proveedor_de_fecha, generos: generos_habilitados)
  end

  def pedidos_de_calificacion
    PedidosDeCalificacion.new(
      repositorio_calificaciones_pendientes: @repositorio_calificaciones_pendientes,
      repositorio_calificaciones: @repositorio_calificaciones,
      repositorio_visualizaciones: @repositorio_visualizaciones
    )
  end

  def opiniones
    Opiniones.new(@repositorios)
  end

  def informacion_de_contenidos = InformacionDeContenidos.new(@repositorios,
                                                              @proveedor_de_informacion)

  def pedir_calificacion_de_contenido_con_capitulos(usuario, imdb_id_capitulo, pedidos)
    miniserie = @repositorio_contenidos.buscar_miniserie_de_un_capitulo(imdb_id_capitulo)
    return pedidos.al_completar_miniserie(usuario, miniserie) if miniserie

    serie = @repositorio_contenidos.buscar_serie_de_un_capitulo(imdb_id_capitulo)
    pedidos.al_completar_serie(usuario, serie) if serie
  end
end
