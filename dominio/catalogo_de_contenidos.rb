require_relative 'pelicula'
require_relative 'miniserie'
require_relative 'serie'
require_relative 'capitulo'
require_relative '../errors/errors'

class CatalogoDeContenidos
  def initialize(repositorio_contenidos:, proveedor_de_fecha:, generos:)
    @repositorio_contenidos = repositorio_contenidos
    @proveedor_de_fecha = proveedor_de_fecha
    @generos = generos
  end

  def cargar_pelicula(contenido_data)
    validar_generos(contenido_data.generos)
    raise PeliculaYaRegistradaError if @repositorio_contenidos.existe_pelicula?(contenido_data)

    validar_imdb_id_libre(contenido_data.imdb_id)
    guardar(Pelicula.new(contenido_data:, fecha_alta: hoy))
  end

  def editar_pelicula(imdb_id, cambios)
    editar_contenido(imdb_id, cambios, tipo: Pelicula)
  end

  def cargar_miniserie(contenido_data)
    validar_generos(contenido_data.generos)
    raise MiniserieYaRegistradaError if @repositorio_contenidos.existe_miniserie?(contenido_data)

    validar_imdb_id_libre(contenido_data.imdb_id)
    guardar(Miniserie.new(contenido_data:, fecha_alta: hoy))
  end

  def editar_miniserie(imdb_id, cambios)
    editar_contenido(imdb_id, cambios, tipo: Miniserie)
  end

  def editar_capitulo_de_miniserie(miniserie_imdb_id, capitulo_imdb_id, cambios)
    editar_capitulo(miniserie_imdb_id, capitulo_imdb_id, cambios, tipo_padre: Miniserie)
  end

  def editar_capitulo_de_serie(serie_imdb_id, capitulo_imdb_id, cambios)
    editar_capitulo(serie_imdb_id, capitulo_imdb_id, cambios, tipo_padre: Serie)
  end

  def cargar_serie(contenido_data)
    validar_generos(contenido_data.generos)
    raise SerieYaRegistradaError if @repositorio_contenidos.existe_serie?(contenido_data)

    validar_imdb_id_libre(contenido_data.imdb_id)
    guardar(Serie.new(contenido_data:, fecha_alta: hoy))
  end

  def editar_serie(imdb_id, cambios)
    editar_contenido(imdb_id, cambios, tipo: Serie)
  end

  def cargar_capitulo_de_miniserie(miniserie_imdb_id, capitulo_data, numero:)
    miniserie = @repositorio_contenidos.buscar_miniseries_por_imdb_id(miniserie_imdb_id).first
    cargar_capitulo(miniserie, capitulo_data, numero:, temporada: 1)
  end

  def cargar_capitulo_de_serie(serie_imdb_id, capitulo_data, numero:, temporada:)
    serie = @repositorio_contenidos.buscar_series_por_imdb_id(serie_imdb_id).first
    cargar_capitulo(serie, capitulo_data, numero:, temporada:)
  end

  def buscar(imdb_id)
    contenido = @repositorio_contenidos.buscar_por_imdb_id(imdb_id)
    raise ContenidoInexistenteError if contenido.nil?

    contenido
  end

  private

  def editar_contenido(imdb_id, cambios, tipo:)
    original = buscar_contenido(imdb_id, tipo)
    editado = original.con_cambios(cambios)
    validar_generos(editado.generos) if cambios.key?(:generos)
    validar_imdb_id_libre(editado.imdb_id) if editado.imdb_id != original.imdb_id

    @repositorio_contenidos.actualizar_contenido(editado, campos: cambios.keys)
  end

  def editar_capitulo(imdb_id_padre, imdb_id_capitulo, cambios, tipo_padre:)
    padre = buscar_contenido(imdb_id_padre, tipo_padre)
    original = padre.buscar_capitulo_por_imdb_id(imdb_id_capitulo)
    raise ContenidoInexistenteError if original.nil?

    editado = original.con_cambios(cambios)
    validar_imdb_id_libre(editado.imdb_id) if editado.imdb_id != original.imdb_id
    @repositorio_contenidos.actualizar_capitulo(padre, editado)
  end

  def buscar_contenido(imdb_id, tipo)
    contenido = buscar(imdb_id)
    raise ContenidoInexistenteError unless contenido.is_a?(tipo)

    contenido
  end

  def validar_generos(generos)
    raise GeneroNoConfiguradoError if (generos - @generos).any?
  end

  def validar_imdb_id_libre(imdb_id)
    raise ImdbIdYaRegistradoError if @repositorio_contenidos.existe_imdb_id?(imdb_id)
  end

  def hoy
    @proveedor_de_fecha.fecha_actual
  end

  def guardar(contenido)
    @repositorio_contenidos.save(contenido)
    contenido
  end

  def cargar_capitulo(contenido, capitulo_data, numero:, temporada:)
    raise ContenidoInexistenteError if contenido.nil?

    capitulo = Capitulo.new(capitulo_data:, numero:, temporada:, fecha_alta: hoy)
    contenido.agregar_capitulo(capitulo)
    @repositorio_contenidos.guardar_capitulo(contenido, capitulo)
    capitulo
  end
end
