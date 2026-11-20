require_relative './abstract_repository'

class RepositorioUsuarios < AbstractRepository
  self.table_name = :usuarios
  self.model_class = 'Usuario'

  def buscar_por_telegram_id(telegram_id)
    fila = dataset.first(telegram_id:)
    fila && load_object(fila)
  end

  def buscar_por_email(email)
    fila = dataset.first(email:)
    fila && load_object(fila)
  end

  def buscar_por_ids(ids) = load_collection(dataset.where(id: ids).all)

  def emails_por_id(ids)
    dataset.where(id: ids).select_map(%i[id email]).to_h
  end

  protected

  def load_object(a_hash)
    Usuario.new(telegram_id: a_hash[:telegram_id], email: a_hash[:email], id: a_hash[:id])
  end

  def changeset(usuario)
    {
      telegram_id: usuario.telegram_id,
      email: usuario.email
    }
  end
end
