require_relative './abstract_repository'

class RepositorioContenidos < AbstractRepository
  self.table_name = :contenidos
  self.model_class = 'Pelicula'

  def existe_pelicula?(pelicula_data)
    dataset.where(
      imdb_id: pelicula_data.imdb_id,
      titulo: pelicula_data.titulo,
      generos: Sequel.pg_array(pelicula_data.generos, :text),
      anio: pelicula_data.anio,
      directores: Sequel.pg_array(pelicula_data.directores, :text)
    ).count.positive?
  end

  protected

  def load_object(fila)
    pelicula_data = PeliculaData.new(imdb_id: fila[:imdb_id], titulo: fila[:titulo],
                                     generos: fila[:generos].to_a, anio: fila[:anio],
                                     directores: fila[:directores].to_a)
    Pelicula.new(pelicula_data:, fecha_alta: fila[:fecha_alta], id: fila[:id])
  end

  def changeset(pelicula)
    {
      tipo: 'pelicula',
      imdb_id: pelicula.imdb_id,
      titulo: pelicula.titulo,
      generos: Sequel.pg_array(pelicula.generos, :text),
      anio: pelicula.anio,
      directores: Sequel.pg_array(pelicula.directores, :text),
      fecha_alta: pelicula.fecha_alta
    }
  end
end
