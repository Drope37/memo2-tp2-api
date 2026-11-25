require 'spec_helper'
require_relative '../../dominio/padron_de_usuarios'
require_relative '../../dominio/usuario'
require_relative '../../persistencia/repositorio_usuarios'

describe PadronDeUsuarios do
  let(:repositorio_usuarios) do
    instance_double('RepositorioUsuarios', save: nil, buscar_por_telegram_id: nil,
                                           buscar_por_email: nil)
  end
  let(:padron) { described_class.new(repositorio_usuarios) }

  it 'guarda un usuario nuevo en el repositorio de usuarios' do
    usuario = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    padron.registrar(usuario)

    expect(repositorio_usuarios).to have_received(:save).with(usuario)
  end

  it 'rechaza registrar una cuenta de Telegram que ya está registrada' do
    usuario = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(1001).and_return(usuario)

    expect do
      padron.registrar(Usuario.new(telegram_id: 1001,
                                   email: 'otro@mail.com'))
    end.to raise_error(CuentaYaRegistradaError)
    expect(repositorio_usuarios).not_to have_received(:save)
  end

  it 'rechaza registrar un mail vinculado a otra cuenta de Telegram' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    allow(repositorio_usuarios).to receive(:buscar_por_email).with('juan@mail.com').and_return(juan)

    expect do
      padron.registrar(Usuario.new(telegram_id: 1002,
                                   email: 'juan@mail.com'))
    end.to raise_error(MailYaRegistradoError)
    expect(repositorio_usuarios).not_to have_received(:save)
  end

  it 'devuelve el usuario registrado de una cuenta de Telegram' do
    usuario = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(1001).and_return(usuario)

    expect(padron.registrado_de_telegram(1001)).to eq usuario
  end

  it 'rechaza una cuenta de Telegram que no está registrada' do
    expect { padron.registrado_de_telegram(3003) }.to raise_error(CuentaNoRegistradaError)
  end

  it 'rechaza un mail que no está registrado' do
    expect { padron.registrado_de_mail('ana@mail.com') }.to raise_error(MailNoRegistradoError)
  end

  it 'pide el mail para buscar un usuario registrado' do
    expect { padron.registrado_de_mail(nil) }.to raise_error(MailRequeridoError)
  end
end
