require_relative '../errors/errors'

class PadronDeUsuarios
  def initialize(repositorio_usuarios)
    @repositorio_usuarios = repositorio_usuarios
  end

  def registrar(usuario)
    unless @repositorio_usuarios.buscar_por_telegram_id(usuario.telegram_id).nil?
      raise CuentaYaRegistradaError
    end
    raise MailYaRegistradoError unless @repositorio_usuarios.buscar_por_email(usuario.email).nil?

    @repositorio_usuarios.save(usuario)
    usuario
  end

  def registrado_de_telegram(telegram_id)
    usuario = @repositorio_usuarios.buscar_por_telegram_id(telegram_id)
    raise CuentaNoRegistradaError if usuario.nil?

    usuario
  end

  def registrado_de_mail(email)
    raise MailRequeridoError if email.nil?

    usuario = @repositorio_usuarios.buscar_por_email(email)
    raise MailNoRegistradoError if usuario.nil?

    usuario
  end
end
