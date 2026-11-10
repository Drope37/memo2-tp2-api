require_relative './abstract_repository'

class RepositorioUsuarios < AbstractRepository
  self.table_name = :usuarios
  self.model_class = 'Usuario'

  def buscar_por_telegram_id(telegram_id)
    load_object(dataset.first(telegram_id:))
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
