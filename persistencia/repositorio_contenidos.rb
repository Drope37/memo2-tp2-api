require_relative './abstract_repository'
require_relative '../dominio/contenido_data'
require_relative '../dominio/pelicula'
require_relative '../dominio/miniserie'

class RepositorioContenidos < AbstractRepository
  self.table_name = :contenidos
  self.model_class = 'Pelicula'

  def existe_pelicula?(contenido_data)
    dataset.where(
      tipo: 'pelicula',
      imdb_id: contenido_data.imdb_id,
      titulo: contenido_data.titulo,
      generos: Sequel.pg_array(contenido_data.generos, :text),
      anio: contenido_data.anio,
      directores: Sequel.pg_array(contenido_data.directores, :text)
    ).count.positive?
  end

  def existe_miniserie?(contenido_data)
    dataset.where(
      tipo: 'miniserie',
      imdb_id: contenido_data.imdb_id,
      titulo: contenido_data.titulo,
      generos: Sequel.pg_array(contenido_data.generos, :text),
      anio: contenido_data.anio,
      directores: Sequel.pg_array(contenido_data.directores, :text)
    ).count.positive?
  end

  protected

  def load_object(fila)
    datos = {
      imdb_id: fila[:imdb_id],
      titulo: fila[:titulo],
      generos: fila[:generos].to_a,
      anio: fila[:anio],
      directores: fila[:directores].to_a
    }
    atributos = {
      fecha_alta: fila[:fecha_alta],
      id: fila[:id]
    }

    contenido_data = ContenidoData.new(**datos)

    case fila[:tipo]
    when 'pelicula'
      Pelicula.new(contenido_data:, **atributos)
    when 'miniserie'
      Miniserie.new(contenido_data:, **atributos)
    else
      raise "Tipo de contenido desconocido: #{fila[:tipo]}"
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

  def tipo_de_contenido(contenido)
    case contenido
    when Pelicula then 'pelicula'
    when Miniserie then 'miniserie'
    else raise ArgumentError, 'Tipo de contenido desconocido'
    end
  end
end
