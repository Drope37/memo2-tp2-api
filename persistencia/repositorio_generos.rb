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

  def deshabilitar(nombre) = con_nombre(nombre).update(habilitado: false)

  def volver_a_habilitar(nombre) = con_nombre(nombre).update(habilitado: true)

  def existe_nombre?(nombre) = !con_nombre(nombre).first.nil?

  def nombre_guardado(nombre) = con_nombre(nombre).get(:nombre)

  private

  def con_nombre(nombre)
    DB[:generos].where(Sequel.function(:lower, :nombre) => nombre.downcase)
  end
end
