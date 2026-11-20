require 'spec_helper'
require 'date'
require_relative '../../adaptadores/proveedor_de_fecha_real'

describe ProveedorDeFechaReal do
  it 'devuelve la fecha del sistema como fecha actual' do
    expect(described_class.new.fecha_actual).to eq Date.today
  end
end
