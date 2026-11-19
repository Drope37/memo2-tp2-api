require 'integration_helper'
require_relative '../../dominio/usuario'
require_relative '../../persistencia/repositorio_usuarios'

describe 'RepositorioUsuarios', :integration do
  it 'deberia guardar y asignar id si el usuario es nuevo' do
    juan = Usuario.new(telegram_id: 1001, email: 'juan@test.com')
    RepositorioUsuarios.new.save(juan)
    expect(juan.id).not_to be_nil
  end

  it 'deberia recuperar todos' do
    repositorio = RepositorioUsuarios.new
    cantidad_de_usuarios_iniciales = repositorio.all.size
    juan = Usuario.new(telegram_id: 1001, email: 'juan@test.com')
    repositorio.save(juan)
    expect(repositorio.all.size).to be(cantidad_de_usuarios_iniciales + 1)
  end

  it 'recupera el usuario guardado con su cuenta de Telegram y su mail' do
    repositorio = RepositorioUsuarios.new
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    repositorio.save(juan)

    recuperado = repositorio.find(juan.id)

    expect([recuperado.telegram_id, recuperado.email]).to eq [1001, 'juan@mail.com']
  end

  it 'busca al usuario por su cuenta de Telegram' do
    repositorio = RepositorioUsuarios.new
    repositorio.save(Usuario.new(telegram_id: 1001, email: 'juan@mail.com'))

    encontrado = repositorio.buscar_por_telegram_id(1001)

    expect(encontrado.email).to eq 'juan@mail.com'
  end

  it 'no encuentra usuario si la cuenta de Telegram no está registrada' do
    expect(RepositorioUsuarios.new.buscar_por_telegram_id(1001)).to be_nil
  end

  it 'busca un usuario por su mail' do
    repositorio = RepositorioUsuarios.new
    repositorio.save(Usuario.new(telegram_id: 1001, email: 'juan@mail.com'))

    expect(repositorio.buscar_por_email('juan@mail.com').telegram_id).to eq 1001
  end

  it 'devuelve los mails de los usuarios pedidos, por id' do
    repositorio = RepositorioUsuarios.new
    juan = Usuario.new(telegram_id: 1001, email: 'juan@mail.com')
    ana = Usuario.new(telegram_id: 1002, email: 'ana@mail.com')
    beto = Usuario.new(telegram_id: 1003, email: 'beto@mail.com')
    [juan, ana, beto].each { |usuario| repositorio.save(usuario) }

    expect(repositorio.emails_por_id([juan.id, beto.id]))
      .to eq(juan.id => 'juan@mail.com', beto.id => 'beto@mail.com')
  end
end
