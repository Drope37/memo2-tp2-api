require_relative 'catalogo_de_contenidos'
require_relative 'generos'
require_relative 'edicion_de_contenidos'

class CatalogoDeNetflix
  def initialize(repositorios:, proveedor_de_fecha:)
    @repositorios = repositorios
    @proveedor_de_fecha = proveedor_de_fecha
  end

  def cargar_pelicula(contenido_data) = catalogo.cargar_pelicula(contenido_data)

  def editar_pelicula(imdb_id, cambios) = edicion.editar_pelicula(imdb_id, cambios)

  def cargar_miniserie(contenido_data) = catalogo.cargar_miniserie(contenido_data)

  def editar_miniserie(imdb_id, cambios) = edicion.editar_miniserie(imdb_id, cambios)

  def cargar_capitulo_de_miniserie(miniserie_imdb_id, capitulo_data, numero:)
    catalogo.cargar_capitulo_de_miniserie(miniserie_imdb_id, capitulo_data, numero:)
  end

  def editar_capitulo_de_miniserie(miniserie_imdb_id, capitulo_imdb_id, cambios)
    edicion.editar_capitulo_de_miniserie(miniserie_imdb_id, capitulo_imdb_id, cambios)
  end

  def cargar_serie(contenido_data) = catalogo.cargar_serie(contenido_data)

  def editar_serie(imdb_id, cambios) = edicion.editar_serie(imdb_id, cambios)

  def cargar_capitulo_de_serie(serie_imdb_id, capitulo_data, numero:, temporada:)
    catalogo.cargar_capitulo_de_serie(serie_imdb_id, capitulo_data, numero:, temporada:)
  end

  def editar_capitulo_de_serie(serie_imdb_id, capitulo_imdb_id, cambios)
    edicion.editar_capitulo_de_serie(serie_imdb_id, capitulo_imdb_id, cambios)
  end

  def generos_habilitados = generos.habilitados

  def habilitar_genero(nombre) = generos.habilitar(nombre)

  def deshabilitar_genero(nombre) = generos.deshabilitar(nombre)

  def volver_a_habilitar_genero(nombre) = generos.volver_a_habilitar(nombre)

  private

  def catalogo
    CatalogoDeContenidos.new(repositorio_contenidos: @repositorios.contenidos,
                             proveedor_de_fecha: @proveedor_de_fecha, generos:)
  end

  def generos = Generos.new(@repositorios.generos, @repositorios.contenidos)

  def edicion
    EdicionDeContenidos.new(repositorio_contenidos: @repositorios.contenidos, generos:)
  end
end
