require 'spec_helper'
require 'date'
require_relative '../../dominio/novedades_semanales'
require_relative '../../adaptadores/proveedor_de_fecha_fija'
require_relative '../../persistencia/repositorio_contenidos'

describe NovedadesSemanales do
  it 'son los contenidos cargados en los ultimos 7 dias' do
    repositorio_contenidos = instance_double(RepositorioContenidos,
                                             contenidos_cargados_desde: [:matrix])
    proveedor_de_fecha = ProveedorDeFechaFija.new(Date.new(2026, 11, 10))
    novedades = described_class.new(repositorio_contenidos, proveedor_de_fecha)

    expect(novedades.contenidos).to eq [:matrix]
    expect(repositorio_contenidos).to have_received(:contenidos_cargados_desde)
      .with(Date.new(2026, 11, 3))
  end
end
