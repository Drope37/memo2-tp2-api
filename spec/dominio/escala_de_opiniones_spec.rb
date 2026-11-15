require 'spec_helper'
require_relative '../../dominio/escala_de_opiniones'

describe EscalaDeOpiniones do
  context 'con diez calificaciones 5, 5, 4, 4, 4, 4, 3, 3, 3 y 2 (OP1)' do
    let(:escala) { described_class.new([5, 5, 4, 4, 4, 4, 3, 3, 3, 2]) }

    it 'el 5 es Super Like' do
      expect(escala.opinion_de(5)).to eq(Opinion::SUPER_LIKE)
    end
  end
end
