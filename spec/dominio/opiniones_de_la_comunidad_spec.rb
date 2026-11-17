require 'spec_helper'
require_relative '../../dominio/opiniones_de_la_comunidad'

describe OpinionesDeLaComunidad do
  it 'calcula la opinión de cada usuario con su propia escala' do
    puntajes = { 1 => { 'tt1' => 5 }, 2 => { 'tt9' => 5, 'tt1' => 3} }

    opiniones = described_class.new(puntajes).opiniones.map { |o| [o.imdb_id, o.opinion] }

    expect(opiniones).to contain_exactly(['tt1', Opinion::SUPER_LIKE],
                                         ['tt9', Opinion::SUPER_LIKE], ['tt1', Opinion::LIKE])
  end
end
