require 'spec_helper'
require_relative '../../dominio/identificable'

describe Identificable do
  let(:entidad) do
    Class.new { include Identificable }.new
  end

  it 'asigna el id a una entidad que no tiene' do
    entidad.asignar_id(7)

    expect(entidad.id).to eq 7
  end

  it 'no permite cambiar el id de una entidad que ya tiene uno' do
    entidad.asignar_id(7)

    expect { entidad.asignar_id(8) }.to raise_error(IdYaAsignadoError)
    expect(entidad.id).to eq 7
  end
end
