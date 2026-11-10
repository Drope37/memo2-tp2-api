require_relative 'pelicula'
require_relative 'miniserie'
require_relative 'contenido_data'
require_relative 'usuario'
require_relative '../errors/errors'

class FiuFlix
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

  def cargar_peliculas(peliculas_data)
    peliculas_data.map { |contenido_data| cargar_pelicula(contenido_data) }
  end

  def registrar_usuario(telegram_id:, email:)
    raise CuentaYaRegistradaError unless usuario_de_telegram(telegram_id).nil?

    usuario = Usuario.new(telegram_id:, email:)
    @repositorio_usuarios.save(usuario)
    usuario
  end

  def usuario_de_telegram(telegram_id)
    @repositorio_usuarios.buscar_por_telegram_id(telegram_id)
  end

  def cargar_miniserie(contenido_data)
    raise GeneroNoConfiguradoError if (contenido_data.generos - @generos).any?
    raise MiniserieYaRegistradaError if @repositorio_contenidos.existe_miniserie?(contenido_data)

    miniserie = Miniserie.new(contenido_data: contenido_data,
                              fecha_alta: @proveedor_de_fecha.fecha_actual)
    @repositorio_contenidos.save(miniserie)
    miniserie
  end

  def cargar_miniseries(miniseries_data)
    miniseries_data.map { |contenido_data| cargar_miniserie(contenido_data) }
  end
end
