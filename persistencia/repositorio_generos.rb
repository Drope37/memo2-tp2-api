require 'sequel'

class RepositorioGeneros
  def save(nombre)
    return if existe_nombre?(nombre)

    DB[:generos]
      .insert_conflict(target: :nombre)
      .insert(nombre: nombre, habilitado: true)
  end

  def habilitados
    DB[:generos].where(habilitado: true).order(:id).select_map(:nombre)
  end

  def deshabilitar(nombre)
    DB[:generos]
      .where(Sequel.function(:lower, :nombre) => nombre.downcase)
      .update(habilitado: false)
  end

  def volver_a_habilitar(nombre)
    DB[:generos]
      .where(Sequel.function(:lower, :nombre) => nombre.downcase)
      .update(habilitado: true)
  end

  def existe_nombre?(nombre)
    !DB[:generos]
      .where(Sequel.function(:lower, :nombre) => nombre.downcase)
      .first.nil?
  end
end
