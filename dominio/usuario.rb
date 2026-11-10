class Usuario
  attr_reader :telegram_id, :email, :updated_on, :created_on
  attr_accessor :id

  def initialize(telegram_id:, email:, id: nil)
    @telegram_id = telegram_id
    @email = email
    @id = id
  end
end
