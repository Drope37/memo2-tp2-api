require_relative '../errors/errors'

class PadronDeUsuarios
  def initialize(repositorio_usuarios)
    @repositorio_usuarios = repositorio_usuarios
  end

  def registrar(usuario)
    unless @repositorio_usuarios.buscar_por_telegram_id(usuario.telegram_id).nil?
      raise CuentaYaRegistradaError
    end

    @repositorio_usuarios.save(usuario)
    usuario
  end
end
