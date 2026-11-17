require_relative './abstract_repository'
require_relative '../dominio/visualizacion'

class RepositorioVisualizaciones < AbstractRepository
  self.table_name = :visualizaciones
  self.model_class = 'Visualizacion'

  def cantidad(usuario_id:, imdb_id:)
    dataset.where(usuario_id:, imdb_id:).count
  end

  def vio?(usuario_id:, imdb_id:)
    !dataset.where(usuario_id:, imdb_id:).empty?
  end

  def imdb_ids_vistos(usuario_id:)
    dataset.where(usuario_id:).select_map(:imdb_id).uniq
  end

  protected

  def load_object(fila)
    Visualizacion.new(usuario_id: fila[:usuario_id], imdb_id: fila[:imdb_id], id: fila[:id])
  end

  def changeset(visualizacion)
    {
      usuario_id: visualizacion.usuario_id,
      imdb_id: visualizacion.imdb_id
    }
  end
end
