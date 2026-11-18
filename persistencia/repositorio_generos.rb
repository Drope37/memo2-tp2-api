require 'sequel'

class RepositorioGeneros
  def save(nombre)
    DB[:generos]
      .insert_conflict(target: :nombre)
      .insert(nombre: nombre, habilitado: true)
  end

  def habilitados
    DB[:generos].where(habilitado: true).order(:id).select_map(:nombre)
  end
end
