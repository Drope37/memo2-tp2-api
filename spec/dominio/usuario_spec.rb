require 'spec_helper'
require_relative '../../dominio/usuario'

describe Usuario do
  it 'tiene la cuenta de Telegram y el mail con los que se registró' do
    usuario = described_class.new(telegram_id: 1001, email: 'juan@mail.com')

    expect([usuario.telegram_id, usuario.email]).to eq [1001, 'juan@mail.com']
  end
end
