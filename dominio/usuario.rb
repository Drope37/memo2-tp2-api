require_relative '../errors/errors'

class Usuario
  attr_reader :telegram_id, :email, :updated_on, :created_on
  attr_accessor :id

  def initialize(telegram_id:, email:, id: nil)
    raise CuentaRequeridaError if telegram_id.nil?
    raise MailRequeridoError if email.nil?
    raise MailInvalidoError unless formato_valido?(email)

    @telegram_id = telegram_id
    @email = email
    @id = id
  end

  private

  def formato_valido?(email)
    nombre, dominio = email.split('@', 2)
    return false if nombre.to_s.empty? || dominio.to_s.empty?

    !dominio.include?('@') && !email.match?(/\s/)
  end
end
