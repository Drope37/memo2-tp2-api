require_relative './abstract_repository'
require_relative './repositorio_usuarios'
require_relative './repositorio_contenidos'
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

  def puntajes_de_quienes_calificaron(imdb_ids)
    usuarios = dataset.where(imdb_id: imdb_ids).select(:usuario_id)
    agrupar_por_usuario(dataset.where(usuario_id: usuarios))
  end

  def de_quienes_calificaron(imdb_ids)
    usuarios = dataset.where(imdb_id: imdb_ids).select(:usuario_id)
    armar_calificaciones(dataset.where(usuario_id: usuarios).all)
  end

  def de_usuario(usuario) = armar_calificaciones(dataset.where(usuario_id: usuario.id).all)

  def calificada?(usuario_id:, imdb_id:)
    !dataset.where(usuario_id:, imdb_id:).empty?
  end

  protected

  def load_object(fila)
    Calificacion.new(usuario: RepositorioUsuarios.new.find(fila[:usuario_id]),
                     contenido: RepositorioContenidos.new.buscar_por_imdb_id(fila[:imdb_id]),
                     puntaje: fila[:puntaje], id: fila[:id])
  end

  def changeset(calificacion)
    { usuario_id: calificacion.usuario.id, imdb_id: calificacion.imdb_id,
      puntaje: calificacion.puntaje }
  end

  private

  def agrupar_por_usuario(calificaciones)
    calificaciones.select_map(%i[usuario_id imdb_id puntaje]).group_by(&:first)
                  .transform_values do |filas|
      filas.to_h { |_, imdb_id, puntaje| [imdb_id, puntaje] }
    end
  end

  def armar_calificaciones(filas)
    usuarios = usuarios_de(filas)
    contenidos = contenidos_de(filas)
    filas.map do |fila|
      Calificacion.new(usuario: usuarios[fila[:usuario_id]], contenido: contenidos[fila[:imdb_id]],
                       puntaje: fila[:puntaje], id: fila[:id])
    end
  end

  def usuarios_de(filas)
    ids = filas.map { |fila| fila[:usuario_id] }.uniq
    RepositorioUsuarios.new.buscar_por_ids(ids).to_h { |usuario| [usuario.id, usuario] }
  end

  def contenidos_de(filas)
    imdb_ids = filas.map { |fila| fila[:imdb_id] }.uniq
    contenidos = RepositorioContenidos.new.buscar_por_imdb_ids(imdb_ids)
    contenidos.to_h { |contenido| [contenido.imdb_id, contenido] }
  end
end
