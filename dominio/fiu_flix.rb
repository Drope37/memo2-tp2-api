require_relative 'pelicula'
require_relative 'miniserie'
require_relative 'serie'
require_relative 'capitulo'
require_relative 'contenido_data'
require_relative 'usuario'
require_relative '../errors/errors'
require_relative 'padron_de_usuarios'

class FiuFlix
  DIAS_DE_NOVEDADES = 7

  def initialize(repositorio_contenidos:, repositorio_usuarios:, proveedor_de_fecha:, generos:)
    @repositorio_contenidos = repositorio_contenidos
    @repositorio_usuarios = repositorio_usuarios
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
    raise ContenidoInexistenteError if miniserie.nil?

    capitulo = Capitulo.new(capitulo_data:,
                            numero:,
                            fecha_alta: @proveedor_de_fecha.fecha_actual)
    miniserie.agregar_capitulo(capitulo)
    @repositorio_contenidos.guardar_capitulo(miniserie, capitulo)
    capitulo
  end

  def cargar_capitulo_de_serie(serie_imdb_id, capitulo_data, numero:, temporada:)
    serie = @repositorio_contenidos.buscar_series_por_imdb_id(serie_imdb_id).first
    raise ContenidoInexistenteError if serie.nil?

    capitulo = Capitulo.new(capitulo_data:,
                            numero:,
                            temporada:,
                            fecha_alta: @proveedor_de_fecha.fecha_actual)
    serie.agregar_capitulo(capitulo)
    @repositorio_contenidos.guardar_capitulo(serie, capitulo)
    capitulo
  end
end
