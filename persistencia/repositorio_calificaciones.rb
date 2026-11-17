require_relative './abstract_repository'
require_relative '../dominio/calificacion'

class RepositorioCalificaciones < AbstractRepository
  self.table_name = :calificaciones
  self.model_class = 'Calificacion'

  def puntaje_de(usuario_id:, imdb_id:)
    fila = dataset.first(usuario_id:, imdb_id:)
    fila && fila[:puntaje]
  end

  def puntajes_de(usuario_id:)
    dataset.where(usuario_id:).map(:puntaje)
  end

  def puntajes_por_usuario
    dataset.select_map(%i[usuario_id imdb_id
                          puntaje]).group_by(&:first).transform_values do |filas|
      filas.to_h do |_, imdb_id, puntaje|
        [imdb_id, puntaje]
      end
    end
  end

  def calificada?(usuario_id:, imdb_id:)
    !dataset.where(usuario_id:, imdb_id:).empty?
  end

  protected

  def changeset(calificacion)
    { usuario_id: calificacion.usuario_id, imdb_id: calificacion.imdb_id,
      puntaje: calificacion.puntaje }
  end
end
