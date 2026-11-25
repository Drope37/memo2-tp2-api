require_relative './abstract_repository'
require_relative '../dominio/calificacion_pendiente'
require_relative './repositorio_usuarios'
require_relative './repositorio_contenidos'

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

  def buscar(id)
    fila = dataset.first(id:)
    fila && load_object(fila)
  end

  def sin_preguntar
    load_collection(dataset.where(preguntada: false))
  end

  protected

  def load_object(fila)
    usuario = RepositorioUsuarios.new.find(fila[:usuario_id])
    contenido = RepositorioContenidos.new.buscar_por_imdb_id(fila[:imdb_id])
    CalificacionPendiente.new(usuario:, contenido:, preguntada: fila[:preguntada], id: fila[:id])
  end

  def changeset(pendiente)
    { usuario_id: pendiente.usuario.id, imdb_id: pendiente.imdb_id,
      preguntada: pendiente.preguntada? }
  end
end
