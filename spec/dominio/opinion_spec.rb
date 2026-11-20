require 'spec_helper'
require_relative '../../dominio/opinion'

describe Opinion do
  it 'sabe cuantos puntos vale cada opinión' do
    puntos = [Opinion::SUPER_LIKE, Opinion::LIKE, Opinion::DISLIKE,
              Opinion::SIN_DEFINIR].map(&:puntos)

    expect(puntos).to eq [2, 1, -1, 0]
  end

  it 'sabe su nombre' do
    expect(Opinion::SUPER_LIKE.nombre).to eq 'Super Like'
  end
end
