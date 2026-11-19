require 'integration_helper'
require_relative '../../persistencia/estado_de_la_base'

describe EstadoDeLaBase, :integration do
  it 'está disponible cuando la base responde' do
    expect(described_class.new(DB).disponible?).to be true
  end

  it 'no está disponible cuando la base no responde' do
    db = instance_double(Sequel::Database)
    allow(db).to receive(:fetch).and_raise(Sequel::DatabaseConnectionError)

    expect(described_class.new(db).disponible?).to be false
  end
end
