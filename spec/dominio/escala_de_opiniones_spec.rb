require 'spec_helper'
require_relative '../../dominio/escala_de_opiniones'

describe EscalaDeOpiniones do
  context 'con diez calificaciones 5, 5, 4, 4, 4, 4, 3, 3, 3 y 2 (OP1)' do
    let(:escala) { described_class.new([5, 5, 4, 4, 4, 4, 3, 3, 3, 2]) }

    it 'el 5 es Super Like' do
      expect(escala.opinion_de(5)).to eq(Opinion::SUPER_LIKE)
    end

    it 'el 4 es Like' do
      expect(escala.opinion_de(4)).to eq(Opinion::LIKE)
    end

    it 'el 3 y el 2 son Dislike' do
      expect(escala.opinion_de(3)).to eq(Opinion::DISLIKE)
      expect(escala.opinion_de(2)).to eq(Opinion::DISLIKE)
    end
  end

  context 'con 5, 5, 4, 4, 3, 3, 3, 2, 1 y 1 (OP3)' do
    let(:escala) { described_class.new([5, 5, 4, 4, 3, 3, 3, 2, 1, 1]) }

    it 'el 5 es Super Like' do
      expect(escala.opinion_de(5)).to eq(Opinion::SUPER_LIKE)
    end

    it 'el 4 y el 3 son Like' do
      expect(escala.opinion_de(4)).to eq(Opinion::LIKE)
      expect(escala.opinion_de(3)).to eq(Opinion::LIKE)
    end

    it 'el 2 y el 1 son Dislike' do
      expect(escala.opinion_de(2)).to eq(Opinion::DISLIKE)
      expect(escala.opinion_de(1)).to eq(Opinion::DISLIKE)
    end
  end

  context 'con 5, 4, 4, 3, 3, 3, 2, 2, 1 y 1 (OP4)' do
    let(:escala) { described_class.new([5, 4, 4, 3, 3, 3, 2, 2, 1, 1]) }

    it 'el 5 y el 4 son Super Like' do
      expect(escala.opinion_de(5)).to eq(Opinion::SUPER_LIKE)
      expect(escala.opinion_de(4)).to eq(Opinion::SUPER_LIKE)
    end

    it 'el 3 es Like' do
      expect(escala.opinion_de(3)).to eq(Opinion::LIKE)
    end

    it 'el 2 y el 1 son Dislike' do
      expect(escala.opinion_de(2)).to eq(Opinion::DISLIKE)
      expect(escala.opinion_de(1)).to eq(Opinion::DISLIKE)
    end
  end

  it 'con una sola calificación, es Super Like (OP9)' do
    expect(described_class.new([4]).opinion_de(4)).to eq(Opinion::SUPER_LIKE)
  end

  it 'con 5, 3 y 1, el 5 es Super Like, el 3 es Like y el 1 es Dislike (OP10)' do
    escala = described_class.new([5, 3, 1])
    expect(escala.opinion_de(5)).to eq(Opinion::SUPER_LIKE)
    expect(escala.opinion_de(3)).to eq(Opinion::LIKE)
    expect(escala.opinion_de(1)).to eq(Opinion::DISLIKE)
  end

  it 'con todas iguales, todas son Super Like (OP11)' do
    expect(described_class.new([4, 4, 4, 4, 4]).opinion_de(4)).to eq(Opinion::SUPER_LIKE)
  end

  it 'sin puntaje, la opinion es Sin definir (OP6)' do
    expect(described_class.new([4]).opinion_de(nil)).to eq(Opinion::SIN_DEFINIR)
  end
end
