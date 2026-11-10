require 'spec_helper'
require_relative '../../dominio/usuario'

describe Usuario do
  it 'tiene la cuenta de Telegram y el mail con los que se registró' do
    usuario = described_class.new(telegram_id: 1001, email: 'juan@mail.com')

    expect([usuario.telegram_id, usuario.email]).to eq [1001, 'juan@mail.com']
  end

  it 'no se puede crear sin mail' do
    expect { described_class.new(telegram_id: 1001, email: nil) }.to raise_error(MailRequeridoError)
  end

  it 'no se puede crear sin cuenta de Telegram' do
    expect { described_class.new(telegram_id: nil, email: 'juan@mail.com') }
      .to raise_error(CuentaRequeridaError)
  end

  it 'no se puede crear con un mail sin @' do
    expect do
      described_class.new(telegram_id: 1001, email: 'juan.mail.com')
    end.to raise_error(MailInvalidoError)
  end

  it 'no se puede crear con un mail sin dominio' do
    expect do
      described_class.new(telegram_id: 1001, email: 'juan@')
    end.to raise_error(MailInvalidoError)
  end

  it 'no se puede crear con un mail sin nombre' do
    expect do
      described_class.new(telegram_id: 1001, email: '@mail.com')
    end.to raise_error(MailInvalidoError)
  end

  it 'no se puede crear con un mail vacío' do
    expect { described_class.new(telegram_id: 1001, email: '') }.to raise_error(MailInvalidoError)
  end

  it 'no se puede crear con un mail con espacios en el medio' do
    expect do
      described_class.new(telegram_id: 1001, email: 'juan @mail.com')
    end.to raise_error(MailInvalidoError)
  end

  it 'no se puede crear con un mail con dos arrobas' do
    expect do
      described_class.new(telegram_id: 1001, email: 'juan@@mail.com')
    end.to raise_error(MailInvalidoError)
  end

  it 'guarda el mail sin espacios alrededor y en minusculas' do
    usuario = described_class.new(telegram_id: 1001, email: ' Juan@Mail.com ')
    expect(usuario.email).to eq 'juan@mail.com'
  end
end
