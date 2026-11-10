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
end
