require_relative './abstract_repository'

class RepositorioContenidos < AbstractRepository
  self.table_name = :contenidos
  self.model_class = 'Pelicula'

  def existe_pelicula?(pelicula_data)
    dataset.where(
      tipo: 'pelicula',
      imdb_id: pelicula_data.imdb_id,
      titulo: pelicula_data.titulo,
      generos: Sequel.pg_array(pelicula_data.generos, :text),
      anio: pelicula_data.anio,
      directores: Sequel.pg_array(pelicula_data.directores, :text)
    ).count.positive?
  end

  def existe_miniserie?(miniserie_data)
    dataset.where(
      tipo: 'miniserie',
      imdb_id: miniserie_data.imdb_id,
      titulo: miniserie_data.titulo,
      generos: Sequel.pg_array(miniserie_data.generos, :text),
      anio: miniserie_data.anio,
      directores: Sequel.pg_array(miniserie_data.directores, :text)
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

    case fila[:tipo]
    when 'pelicula'
      pelicula_data = PeliculaData.new(**datos)
      Pelicula.new(pelicula_data:, **atributos)
    when 'miniserie'
      miniserie_data = MiniserieData.new(**datos)
      Miniserie.new(miniserie_data:, **atributos)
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
