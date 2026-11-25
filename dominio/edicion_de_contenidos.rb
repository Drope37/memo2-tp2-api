require_relative 'pelicula'
require_relative 'miniserie'
require_relative 'serie'
require_relative '../errors/errors'

class EdicionDeContenidos
  def initialize(repositorio_contenidos:, generos:)
    @repositorio_contenidos = repositorio_contenidos
    @generos = generos
  end

  def editar_pelicula(imdb_id, cambios) = editar_contenido(imdb_id, cambios, tipo: Pelicula)

  def editar_miniserie(imdb_id, cambios) = editar_contenido(imdb_id, cambios, tipo: Miniserie)

  def editar_serie(imdb_id, cambios) = editar_contenido(imdb_id, cambios, tipo: Serie)

  def editar_capitulo_de_miniserie(miniserie_imdb_id, capitulo_imdb_id, cambios)
    editar_capitulo(miniserie_imdb_id, capitulo_imdb_id, cambios, tipo_padre: Miniserie)
  end

  def editar_capitulo_de_serie(serie_imdb_id, capitulo_imdb_id, cambios)
    editar_capitulo(serie_imdb_id, capitulo_imdb_id, cambios, tipo_padre: Serie)
  end

  private

  def editar_contenido(imdb_id, cambios, tipo:)
    original = buscar_contenido(imdb_id, tipo)
    editado = original.con_cambios(cambios)
    @generos.validar_habilitados(editado.generos) if cambios.key?(:generos)
    validar_imdb_id_libre(editado.imdb_id) if editado.imdb_id != original.imdb_id

    @repositorio_contenidos.actualizar_contenido(editado, campos: cambios.keys)
  end

  def editar_capitulo(imdb_id_padre, imdb_id_capitulo, cambios, tipo_padre:)
    padre = buscar_contenido(imdb_id_padre, tipo_padre)
    original = padre.buscar_capitulo_por_imdb_id(imdb_id_capitulo)
    raise CapituloInexistenteError if original.nil?

    editado = original.con_cambios(cambios)
    validar_imdb_id_libre(editado.imdb_id) if editado.imdb_id != original.imdb_id
    @repositorio_contenidos.actualizar_capitulo(padre, editado)
  end

  def buscar_contenido(imdb_id, tipo)
    contenido = @repositorio_contenidos.buscar_por_imdb_id(imdb_id)
    raise ContenidoInexistenteError unless contenido.is_a?(tipo)

    contenido
  end

  def validar_imdb_id_libre(imdb_id)
    raise ImdbIdYaRegistradoError if @repositorio_contenidos.existe_imdb_id?(imdb_id)
  end
end
