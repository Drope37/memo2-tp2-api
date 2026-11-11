require_relative './abstract_repository'
require_relative '../dominio/contenido_data'
require_relative '../dominio/pelicula'
require_relative '../dominio/miniserie'
require_relative '../dominio/capitulo'
require_relative '../dominio/serie'

class RepositorioContenidos < AbstractRepository
  self.table_name = :contenidos
  self.model_class = 'Contenido'

  def existe_pelicula?(contenido_data) = dataset_de_contenido('pelicula',
                                                              contenido_data).count.positive?

  def existe_miniserie?(contenido_data) = dataset_de_contenido('miniserie',
                                                               contenido_data).count.positive?

  def existe_serie?(contenido_data) = dataset_de_contenido('serie', contenido_data).count.positive?

  def buscar_miniserie_por_data(contenido_data)
    fila = dataset_de_contenido('miniserie', contenido_data).first
    fila ? load_object(fila) : nil
  end

  def buscar_miniseries_por_imdb_id(imdb_id) = load_collection(dataset.where(tipo: 'miniserie',
                                                                             imdb_id: imdb_id).all)

  def buscar_series_por_imdb_id(imdb_id) = load_collection(dataset.where(tipo: 'serie',
                                                                         imdb_id:).all)

  def guardar_capitulo(miniserie, capitulo)
    capitulo.id = DB[:capitulos].insert(
      contenido_id: miniserie.id,
      imdb_id: capitulo.imdb_id,
      temporada: capitulo.temporada,
      numero: capitulo.numero,
      titulo: capitulo.titulo,
      anio: capitulo.anio,
      directores: Sequel.pg_array(capitulo.directores, :text),
      fecha_alta: capitulo.fecha_alta,
      created_on: Date.today
    )
    capitulo
  end

  def contenidos_cargados_desde(fecha)
    load_collection dataset.where(Sequel[:fecha_alta] >= fecha).order(Sequel.desc(:fecha_alta))
  end

  protected

  def load_object(fila)
    contenido_data = reconstruir_contenido_data(fila)
    atributos = { fecha_alta: fila[:fecha_alta], id: fila[:id] }

    case fila[:tipo]
    when 'pelicula'
      Pelicula.new(contenido_data:, **atributos)
    when 'miniserie'
      Miniserie.new(contenido_data:, capitulos: cargar_capitulos(fila[:id]), **atributos)
    when 'serie'
      Serie.new(contenido_data:, capitulos: cargar_capitulos(fila[:id]), **atributos)
    else
      raise "Tipo de contenido desconocido: #{fila[:tipo]}"
    end
  end

  def reconstruir_contenido_data(fila)
    ContenidoData.new(
      imdb_id: fila[:imdb_id],
      titulo: fila[:titulo],
      generos: fila[:generos].to_a,
      anio: fila[:anio],
      directores: fila[:directores].to_a
    )
  end

  def cargar_capitulos(contenido_id)
    DB[:capitulos].where(contenido_id:).order(:temporada, :numero).map do |fila|
      capitulo_data = CapituloData.new(
        imdb_id: fila[:imdb_id],
        titulo: fila[:titulo],
        anio: fila[:anio],
        directores: fila[:directores].to_a
      )

      Capitulo.new(
        capitulo_data:,
        numero: fila[:numero],
        temporada: fila[:temporada],
        fecha_alta: fila[:fecha_alta],
        id: fila[:id]
      )
    end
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
end
