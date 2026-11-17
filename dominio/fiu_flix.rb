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
require_relative 'escala_de_opiniones'
require_relative 'opinion_sobre_contenido'

class FiuFlix
  DIAS_DE_NOVEDADES = 7

  def initialize(repositorios:, proveedor_de_fecha:, generos:)
    @repositorio_contenidos = repositorios.contenidos
    @repositorio_usuarios = repositorios.usuarios
    @repositorio_visualizaciones = repositorios.visualizaciones
    @repositorio_calificaciones_pendientes = repositorios.calificaciones_pendientes
    @repositorio_calificaciones = repositorios.calificaciones
    @proveedor_de_fecha = proveedor_de_fecha
    @generos = generos
  end

  def cargar_pelicula(contenido_data)
    raise GeneroNoConfiguradoError if (contenido_data.generos - @generos).any?
    raise PeliculaYaRegistradaError if @repositorio_contenidos.existe_pelicula?(contenido_data)

    pelicula = Pelicula.new(contenido_data: contenido_data,
                            fecha_alta: @proveedor_de_fecha.fecha_actual)
    @repositorio_contenidos.save(pelicula)
    pelicula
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
    raise GeneroNoConfiguradoError if (contenido_data.generos - @generos).any?
    raise MiniserieYaRegistradaError if @repositorio_contenidos.existe_miniserie?(contenido_data)

    miniserie = Miniserie.new(contenido_data: contenido_data,
                              fecha_alta: @proveedor_de_fecha.fecha_actual)
    @repositorio_contenidos.save(miniserie)
    miniserie
  end

  def cargar_serie(contenido_data)
    raise GeneroNoConfiguradoError if (contenido_data.generos - @generos).any?
    raise SerieYaRegistradaError if @repositorio_contenidos.existe_serie?(contenido_data)

    serie = Serie.new(
      contenido_data:,
      fecha_alta: @proveedor_de_fecha.fecha_actual
    )
    @repositorio_contenidos.save(serie)
    serie
  end

  def cargar_capitulo_de_miniserie(miniserie_imdb_id, capitulo_data, numero:)
    miniserie = @repositorio_contenidos.buscar_miniseries_por_imdb_id(miniserie_imdb_id).first
    cargar_capitulo(miniserie, capitulo_data, numero:, temporada: 1)
  end

  def cargar_capitulo_de_serie(serie_imdb_id, capitulo_data, numero:, temporada:)
    serie = @repositorio_contenidos.buscar_series_por_imdb_id(serie_imdb_id).first
    cargar_capitulo(serie, capitulo_data, numero:, temporada:)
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
      pedir_calificacion_de_contenido_con_capitulos(usuario, imdb_id,
                                                    pedidos)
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

  def pendientes_sin_preguntar
    @repositorio_calificaciones_pendientes.sin_preguntar
  end

  def marcar_pendiente_como_preguntada(id)
    pendiente = @repositorio_calificaciones_pendientes.find(id)
    pendiente.marcar_como_preguntada
    @repositorio_calificaciones_pendientes.save(pendiente)
  end

  def opinion_sobre_contenido(email:, imdb_id:)
    usuario = @repositorio_usuarios.buscar_por_email(email)
    puntajes = @repositorio_calificaciones.puntajes_de(usuario_id: usuario.id)
    puntaje = @repositorio_calificaciones.puntaje_de(usuario_id: usuario.id, imdb_id:)
    opinion = EscalaDeOpiniones.new(puntajes).opinion_de(puntaje)

    OpinionSobreContenido.new(imdb_id:, opinion:)
  end

  private

  def cargar_capitulo(contenido, capitulo_data, numero:, temporada:)
    raise ContenidoInexistenteError if contenido.nil?

    capitulo = Capitulo.new(
      capitulo_data:, numero:, temporada:,
      fecha_alta: @proveedor_de_fecha.fecha_actual
    )
    contenido.agregar_capitulo(capitulo)
    @repositorio_contenidos.guardar_capitulo(contenido, capitulo)
    capitulo
  end

  def pedidos_de_calificacion
    PedidosDeCalificacion.new(
      repositorio_calificaciones_pendientes: @repositorio_calificaciones_pendientes,
      repositorio_calificaciones: @repositorio_calificaciones,
      repositorio_visualizaciones: @repositorio_visualizaciones
    )
  end

  def pedir_calificacion_de_contenido_con_capitulos(usuario, imdb_id_capitulo, pedidos)
    miniserie = @repositorio_contenidos.buscar_miniserie_de_un_capitulo(imdb_id_capitulo)
    return pedidos.al_completar_miniserie(usuario, miniserie) if miniserie

    serie = @repositorio_contenidos.buscar_serie_de_un_capitulo(imdb_id_capitulo)
    pedidos.al_completar_serie(usuario, serie) if serie
  end
end
