require_relative 'identificable'
require_relative '../errors/errors'

class Usuario
  include Identificable

  attr_reader :telegram_id, :email, :updated_on, :created_on

  FORMATO_DE_MAIL = /\A[^@\s]+@[^@\s]+\z/

  def initialize(telegram_id:, email:, id: nil)
    raise CuentaRequeridaError if telegram_id.nil?
    raise CuentaInvalidaError unless telegram_id.is_a?(Integer)
    raise MailRequeridoError if email.nil?

    email = email.strip.downcase
    raise MailInvalidoError unless email.match?(FORMATO_DE_MAIL)

    @telegram_id = telegram_id
    @email = email
    @id = id
  end
end
