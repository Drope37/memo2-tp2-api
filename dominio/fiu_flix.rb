require_relative 'pelicula_data'
require_relative 'pelicula'
require_relative 'miniserie_data'
require_relative 'miniserie'
require_relative 'usuario'
require_relative '../errors/errors'

class FiuFlix
  def initialize(repositorio_contenidos:, repositorio_usuarios:, proveedor_de_fecha:, generos:)
    @repositorio_contenidos = repositorio_contenidos
    @repositorio_usuarios = repositorio_usuarios
    @proveedor_de_fecha = proveedor_de_fecha
    @generos = generos
  end

  def cargar_pelicula(pelicula_data)
    raise GeneroNoConfiguradoError if (pelicula_data.generos - @generos).any?
    raise PeliculaYaRegistradaError if @repositorio_contenidos.existe_pelicula?(pelicula_data)

    pelicula = Pelicula.new(pelicula_data:, fecha_alta: @proveedor_de_fecha.fecha_actual)
    @repositorio_contenidos.save(pelicula)
    pelicula
  end

  def cargar_peliculas(peliculas_data)
    peliculas_data.map { |pelicula_data| cargar_pelicula(pelicula_data) }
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

  def cargar_miniserie(miniserie_data)
    raise GeneroNoConfiguradoError if (miniserie_data.generos - @generos).any?
    raise MiniserieYaRegistradaError if @repositorio_contenidos.existe_miniserie?(miniserie_data)

    miniserie = Miniserie.new(miniserie_data:, fecha_alta: @proveedor_de_fecha.fecha_actual)
    @repositorio_contenidos.save(miniserie)
    miniserie
  end

  def cargar_miniseries(miniseries_data)
    miniseries_data.map { |miniserie_data| cargar_miniserie(miniserie_data) }
  end
end
