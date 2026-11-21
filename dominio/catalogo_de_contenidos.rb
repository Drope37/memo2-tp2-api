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
    validar_generos(contenido_data)
    raise PeliculaYaRegistradaError if @repositorio_contenidos.existe_pelicula?(contenido_data)

    validar_imdb_id_libre(contenido_data)
    guardar(Pelicula.new(contenido_data:, fecha_alta: hoy))
  end

  def editar_pelicula(imdb_id, cambios)
    pelicula_original = @repositorio_contenidos.buscar_por_imdb_id(imdb_id)
    raise ContenidoInexistenteError unless pelicula_original.is_a?(Pelicula)

    pelicula_editada = Pelicula.new(
      contenido_data: datos_contenido_editado(pelicula_original, cambios),
      fecha_alta: pelicula_original.fecha_alta,
      id: pelicula_original.id
    )

    validar_generos(pelicula_editada.contenido_data) if cambios.key?(:generos)

    if pelicula_editada.imdb_id != pelicula_original.imdb_id
      validar_imdb_id_libre(pelicula_editada.contenido_data)
    end

    @repositorio_contenidos.actualizar_pelicula(pelicula_editada)
    pelicula_editada
  end

  def cargar_miniserie(contenido_data)
    validar_generos(contenido_data)
    raise MiniserieYaRegistradaError if @repositorio_contenidos.existe_miniserie?(contenido_data)

    validar_imdb_id_libre(contenido_data)
    guardar(Miniserie.new(contenido_data:, fecha_alta: hoy))
  end

  def editar_miniserie(imdb_id, cambios)
    miniserie_original = @repositorio_contenidos.buscar_por_imdb_id(imdb_id)
    raise ContenidoInexistenteError unless miniserie_original.is_a?(Miniserie)

    editada = Miniserie.new(
      contenido_data: datos_contenido_editado(miniserie_original, cambios),
      fecha_alta: miniserie_original.fecha_alta,
      id: miniserie_original.id,
      capitulos: miniserie_original.capitulos
    )

    validar_generos(editada.contenido_data) if cambios.key?(:generos)
    validar_imdb_id_libre(editada.contenido_data) if editada.imdb_id != miniserie_original.imdb_id
    @repositorio_contenidos.actualizar_miniserie(editada)
    editada
  end

  def editar_capitulo_de_miniserie(miniserie_imdb_id, capitulo_imdb_id, cambios)
    miniserie = @repositorio_contenidos.buscar_miniseries_por_imdb_id(miniserie_imdb_id).first
    raise ContenidoInexistenteError if miniserie.nil?

    original = miniserie.capitulos.find { |capitulo| capitulo.imdb_id == capitulo_imdb_id }
    raise ContenidoInexistenteError if original.nil?
    raise NumeroDeCapituloNoEditableError if cambios.key?(:numero)

    datos = CapituloData.new(
      imdb_id: original.imdb_id,
      titulo: cambios.fetch(:titulo, original.titulo),
      anio: original.anio,
      directores: original.directores
    )
    editado = Capitulo.new(
      capitulo_data: datos, numero: original.numero, temporada: original.temporada,
      fecha_alta: original.fecha_alta, id: original.id
    )

    @repositorio_contenidos.actualizar_capitulo_de_miniserie(miniserie, editado)
    editado
  end

  def cargar_serie(contenido_data)
    validar_generos(contenido_data)
    raise SerieYaRegistradaError if @repositorio_contenidos.existe_serie?(contenido_data)

    validar_imdb_id_libre(contenido_data)
    guardar(Serie.new(contenido_data:, fecha_alta: hoy))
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

  def validar_generos(contenido_data)
    raise GeneroNoConfiguradoError if (contenido_data.generos - @generos).any?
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

  def validar_imdb_id_libre(contenido_data)
    return unless @repositorio_contenidos.existe_imdb_id?(contenido_data.imdb_id)

    raise ImdbIdYaRegistradoError
  end

  def datos_contenido_editado(original, cambios)
    ContenidoData.new(
      imdb_id: cambios.fetch(:imdb_id, original.imdb_id),
      titulo: cambios.fetch(:titulo, original.titulo),
      generos: cambios.fetch(:generos, original.generos),
      anio: cambios.fetch(:anio, original.anio),
      directores: cambios.fetch(:directores, original.directores)
    )
  end
end
