require 'integration_helper'
require_relative '../../dominio/usuario'
require_relative '../../persistencia/repositorio_usuarios'

describe 'RepositorioUsuarios', :integration do
  let(:repositorio) { RepositorioUsuarios.new }
  let(:juan) { Usuario.new(telegram_id: 1001, email: 'juan@mail.com') }
  it 'asigna un id al usuario guardado' do
    repositorio.save(juan)

    expect(juan.id).not_to be_nil
  end

  it 'recupera todos los usuarios guardados' do
    cantidad_inicial = repositorio.all.size
    repositorio.save(juan)

    expect(repositorio.all.size).to be(cantidad_inicial + 1)
  end

  it 'recupera el usuario guardado con su cuenta de Telegram y su mail' do
    repositorio.save(juan)

    expect(repositorio.find(juan.id)).to have_attributes(telegram_id: 1001, email: 'juan@mail.com')
  end

  it 'busca al usuario por su cuenta de Telegram' do
    repositorio.save(juan)

    expect(repositorio.buscar_por_telegram_id(1001).email).to eq 'juan@mail.com'
  end

  it 'no encuentra usuario si la cuenta de Telegram no está registrada' do
    expect(repositorio.buscar_por_telegram_id(1001)).to be_nil
  end

  it 'busca un usuario por su mail' do
    repositorio.save(juan)

    expect(repositorio.buscar_por_email('juan@mail.com').telegram_id).to eq 1001
  end

  it 'devuelve los mails de los usuarios pedidos, por id' do
    ana = Usuario.new(telegram_id: 1002, email: 'ana@mail.com')
    beto = Usuario.new(telegram_id: 1003, email: 'beto@mail.com')
    [juan, ana, beto].each { |usuario| repositorio.save(usuario) }

    expect(repositorio.emails_por_id([juan.id, beto.id]))
      .to eq(juan.id => 'juan@mail.com', beto.id => 'beto@mail.com')
  end

  it 'busca varios usuarios por sus ids' do
    ana = Usuario.new(telegram_id: 1002, email: 'ana@mail.com')
    [juan, ana].each { |usuario| repositorio.save(usuario) }

    expect(repositorio.buscar_por_ids([juan.id, ana.id]).map(&:email))
      .to contain_exactly('juan@mail.com', 'ana@mail.com')
  end
end
