require 'spec_helper'
require_relative '../../dominio/recomendacion_cruzada'

describe RecomendacionCruzada do
  let(:opiniones_con_cuatro_vecinos) do
    {
      1 => { 'tt0133093' => 2 },
      5 => { 'tt0133093' => 2, 'tt0172495' => 2, 'tt0816692' => 2 },
      2 => { 'tt0133093' => 2, 'tt0120338' => 1 },
      3 => { 'tt0133093' => 2, 'tt0903747' => 1 },
      4 => { 'tt0133093' => 2, 'tt7366338' => 1 }
    }
  end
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

  it 'solo influyen los 3 vecinos mas parecidos' do
    recomendacion = described_class.new(
      usuario_id: 1,
      opiniones_por_usuario: opiniones_con_cuatro_vecinos
    )

    candidatos = recomendacion.puntajes_por_contenido.keys - ['tt0133093']
    expect(candidatos).to contain_exactly('tt0120338', 'tt0903747', 'tt7366338')
  end

  it 'permite elegir un único vecino' do
    recomendacion = described_class.new(
      usuario_id: 1,
      opiniones_por_usuario: opiniones_con_cuatro_vecinos,
      cantidad_de_vecinos: 1
    )

    candidatos = recomendacion.puntajes_por_contenido.keys - ['tt0133093']
    expect(candidatos).to contain_exactly('tt0120338')
  end

  it 'descarta un contenido si un usuario afín le dio dislike' do
    opiniones_por_usuario = {
      1 => { 'tt0133093' => 2 },
      2 => { 'tt0133093' => 2, 'tt0120338' => -1, 'tt7366338' => 1 }
    }

    recomendacion = described_class.new(usuario_id: 1, opiniones_por_usuario:)
    puntajes = recomendacion.puntajes_por_contenido

    expect(puntajes).not_to have_key('tt0120338')
    expect(puntajes.fetch('tt7366338')).to be > 0
  end

  it 'no recomienda si el único vecino tiene gustos opuestos' do
    opiniones_por_usuario = {
      1 => { 'tt0133093' => 2 },
      2 => { 'tt0133093' => -1, 'tt0120338' => 2 }
    }

    recomendacion = described_class.new(usuario_id: 1, opiniones_por_usuario:)
    puntajes = recomendacion.puntajes_por_contenido

    expect(puntajes).to be_empty
  end
end
