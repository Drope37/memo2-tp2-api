require_relative './abstract_repository'
require_relative '../dominio/calificacion_pendiente'

class RepositorioCalificacionesPendientes < AbstractRepository
  self.table_name = :calificaciones_pendientes
  self.model_class = 'CalificacionPendiente'

  def cantidad(usuario_id:, imdb_id:)
    dataset.where(usuario_id:, imdb_id:).count
  end

  def borrar(usuario_id:, imdb_id:)
    dataset.where(usuario_id:, imdb_id:).delete
  end

  def existe?(usuario_id:, imdb_id:)
    !dataset.where(usuario_id:, imdb_id:).empty?
  end

  protected

  def load_object(fila)
    CalificacionPendiente.new(usuario_id: fila[:usuario_id], imdb_id: fila[:imdb_id], id: fila[:id])
  end

  def changeset(pendiente)
    { usuario_id: pendiente.usuario_id, imdb_id: pendiente.imdb_id }
  end
end
