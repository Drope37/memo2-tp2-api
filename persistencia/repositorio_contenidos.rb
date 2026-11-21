require_relative './abstract_repository'
require_relative '../dominio/contenido_data'
require_relative '../dominio/pelicula'
require_relative '../dominio/miniserie'
require_relative '../dominio/capitulo'
require_relative '../dominio/serie'
require_relative '../errors/errors'
require_relative './repositorio_capitulos'

class RepositorioContenidos < AbstractRepository
  self.table_name = :contenidos
  self.model_class = 'Contenido'

  def initialize(repositorio_capitulos: RepositorioCapitulos.new)
    super()
    @repositorio_capitulos = repositorio_capitulos
  end

  def existe_pelicula?(data) = dataset_de_contenido('pelicula', data).count.positive?
  def existe_miniserie?(data) = dataset_de_contenido('miniserie', data).count.positive?
  def existe_serie?(data) = dataset_de_contenido('serie', data).count.positive?

  def existe_imdb_id?(imdb_id)
    !dataset.where(imdb_id:).empty? || !DB[:capitulos].where(imdb_id:).empty?
  end

  def buscar_miniseries_por_imdb_id(imdb_id) = load_collection(dataset.where(tipo: 'miniserie',
                                                                             imdb_id:).all)

  def buscar_series_por_imdb_id(imdb_id) = load_collection(dataset.where(tipo: 'serie',
                                                                         imdb_id:).all)

  def buscar_por_titulo(titulo)
    mismo_titulo = { Sequel.function(:lower, :titulo) => Sequel.function(:lower, titulo) }
    load_collection(dataset.where(mismo_titulo).all)
  end

  def buscar_por_imdb_id(imdb_id)
    fila = dataset.first(imdb_id:)
    fila ? load_object(fila) : @repositorio_capitulos.buscar_por_imdb_id(imdb_id)
  end

  def buscar_por_imdb_ids(imdb_ids) = load_collection(dataset.where(imdb_id: imdb_ids).all)

  def guardar_capitulo(contenido_con_capitulos, capitulo)
    @repositorio_capitulos.guardar(contenido_con_capitulos, capitulo)
  end

  def contenidos_cargados_desde(fecha)
    load_collection dataset.where(Sequel[:fecha_alta] >= fecha).order(Sequel.desc(:fecha_alta))
  end

  def del_genero(genero)
    load_collection dataset.where(Sequel.lit('? = ANY(generos)', genero))
  end

  def buscar_miniserie_de_un_capitulo(imdb_id) = de_un_capitulo('miniserie', imdb_id)

  def buscar_serie_de_un_capitulo(imdb_id) = de_un_capitulo('serie', imdb_id)

  def actualizar_contenido(contenido, campos:)
    DB.transaction do
      fila = dataset.where(id: contenido.id, tipo: tipo_de_contenido(contenido))
      registro = fila.for_update.first
      raise ContenidoInexistenteError if registro.nil?

      actualizar_datos(fila, contenido, campos, registro[:imdb_id])
      load_object(fila.first)
    end
  end

  def actualizar_capitulo(padre, capitulo)
    DB.transaction do
      fila = DB[:capitulos].where(id: capitulo.id, contenido_id: padre.id)
      imdb_id_anterior = fila.for_update.get(:imdb_id)
      raise ContenidoInexistenteError if imdb_id_anterior.nil?

      actualizado = @repositorio_capitulos.actualizar(padre, capitulo)
      if imdb_id_anterior != actualizado.imdb_id
        actualizar_referencias(imdb_id_anterior, actualizado.imdb_id)
      end
      actualizado
    end
  end

  protected

  def load_collection(filas)
    filas = filas.to_a
    capitulos = @repositorio_capitulos.de_contenidos(filas.map { |fila| fila[:id] })
    filas.map { |fila| load_object(fila, capitulos.fetch(fila[:id], [])) }
  end

  def load_object(fila, capitulos = nil)
    contenido_data = reconstruir_contenido_data(fila)
    atributos = { fecha_alta: fila[:fecha_alta], id: fila[:id] }

    case fila[:tipo]
    when 'pelicula'
      Pelicula.new(contenido_data:, **atributos)
    when 'miniserie'
      Miniserie.new(contenido_data:, capitulos: capitulos || capitulos_de(fila), **atributos)
    when 'serie'
      Serie.new(contenido_data:, capitulos: capitulos || capitulos_de(fila), **atributos)
    else
      raise "Tipo de contenido desconocido: #{fila[:tipo]}"
    end
  end

  def capitulos_de(fila) = @repositorio_capitulos.de_contenido(fila[:id])

  def reconstruir_contenido_data(fila)
    ContenidoData.new(
      imdb_id: fila[:imdb_id],
      titulo: fila[:titulo],
      generos: fila[:generos].to_a,
      anio: fila[:anio],
      directores: fila[:directores].to_a
    )
  end

  def changeset(contenido)
    {
      tipo: tipo_de_contenido(contenido),
      imdb_id: contenido.imdb_id,
      titulo: contenido.titulo,
      generos: Sequel.pg_array(contenido.generos, :text),
      anio: contenido.anio,
      directores: Sequel.pg_array(contenido.directores, :text),
      fecha_alta: contenido.fecha_alta
    }
  end

  def dataset_de_contenido(tipo, contenido_data)
    dataset.where(
      tipo:,
      imdb_id: contenido_data.imdb_id,
      titulo: contenido_data.titulo,
      generos: Sequel.pg_array(contenido_data.generos, :text),
      anio: contenido_data.anio,
      directores: Sequel.pg_array(contenido_data.directores, :text)
    )
  end

  def tipo_de_contenido(contenido)
    case contenido
    when Pelicula then 'pelicula'
    when Miniserie then 'miniserie'
    when Serie then 'serie'
    else raise ArgumentError, 'Tipo de contenido desconocido'
    end
  end

  private

  def actualizar_datos(fila, contenido, campos, imdb_id_anterior)
    editables = changeset(contenido).slice(:imdb_id, :titulo, :anio, :generos, :directores)
    cambios = editables.slice(*campos)
    fila.update(cambios.merge(updated_on: Date.today))
    imdb_id_nuevo = cambios.fetch(:imdb_id, imdb_id_anterior)
    actualizar_referencias(imdb_id_anterior, imdb_id_nuevo) if imdb_id_nuevo != imdb_id_anterior
  end

  def de_un_capitulo(tipo, imdb_id_capitulo)
    capitulo = DB[:capitulos].first(imdb_id: imdb_id_capitulo)
    fila = capitulo && dataset.first(id: capitulo[:contenido_id], tipo:)
    fila && load_object(fila)
  end

  def actualizar_referencias(imdb_id_anterior, imdb_id_nuevo)
    %i[visualizaciones calificaciones calificaciones_pendientes].each do |tabla|
      DB[tabla].where(imdb_id: imdb_id_anterior).update(imdb_id: imdb_id_nuevo)
    end
  end
end
