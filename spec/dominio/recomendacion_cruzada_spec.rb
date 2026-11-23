require 'spec_helper'
require_relative '../../dominio/recomendacion_cruzada'

describe RecomendacionCruzada do
  it 'pondera los votos de usuarios afines e ignora los gustos opuestos' do
    opiniones_por_usuario = {
      1 => { 'tt0133093' => 2 },
      2 => { 'tt0133093' => 2, 'tt0120338' => 2 },
      3 => { 'tt0133093' => -1, 'tt0120338' => 2, 'tt0903747' => 2 }
    }

    recomendacion = described_class.new(usuario_id: 1, opiniones_por_usuario:)
    puntajes = recomendacion.puntajes_por_contenido

    expect(puntajes.fetch('tt0120338')).to be_within(0.0001).of(Math.sqrt(2))
    expect(puntajes).not_to have_key('tt0903747')
  end
end
