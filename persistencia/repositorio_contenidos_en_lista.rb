require_relative './abstract_repository'
require_relative './repositorio_usuarios'
require_relative './repositorio_contenidos'
require_relative '../dominio/contenido_en_lista'

class RepositorioContenidosEnLista < AbstractRepository
  self.table_name = :contenidos_en_lista
  self.model_class = 'ContenidoEnLista'

  def contenidos_de(usuario_id:)
    load_collection(dataset.where(usuario_id:).order(:id)).map(&:contenido)
  end

  def en_lista?(usuario_id:, imdb_id:) = !dataset.where(usuario_id:, imdb_id:).empty?

  def borrar(usuario_id:, imdb_id:) = dataset.where(usuario_id:, imdb_id:).delete

  protected

  def load_object(fila)
    ContenidoEnLista.new(usuario: RepositorioUsuarios.new.find(fila[:usuario_id]),
                         contenido: RepositorioContenidos.new.buscar_por_imdb_id(fila[:imdb_id]),
                         id: fila[:id])
  end

  def changeset(contenido_en_lista)
    { usuario_id: contenido_en_lista.usuario.id, imdb_id: contenido_en_lista.imdb_id }
  end
end
