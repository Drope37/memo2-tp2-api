require 'spec_helper'
require_relative '../../dominio/escala_de_opiniones'
require_relative '../../dominio/calificacion'
require_relative '../../dominio/usuario'
require_relative '../../dominio/pelicula'

describe EscalaDeOpiniones do
  let(:juan) { Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 1) }

  def calificacion(puntaje)
    Calificacion.new(usuario: juan, contenido: instance_double(Pelicula, imdb_id: 'tt0133093'),
                     puntaje:)
  end

  def calificaciones(*puntajes) = puntajes.map { |puntaje| calificacion(puntaje) }

  context 'con diez calificaciones 5, 5, 4, 4, 4, 4, 3, 3, 2 y 2 (OP1)' do
    let(:escala) { described_class.new(calificaciones(5, 5, 4, 4, 4, 4, 3, 3, 2, 2)) }

    it 'el 5 es Super Like' do
      expect(escala.opinion_de(calificacion(5))).to eq(Opinion::SUPER_LIKE)
    end

    it 'el 4 es Like' do
      expect(escala.opinion_de(calificacion(4))).to eq(Opinion::LIKE)
    end

    it 'el 3 y el 2 son Dislike' do
      expect(escala.opinion_de(calificacion(3))).to eq(Opinion::DISLIKE)
      expect(escala.opinion_de(calificacion(2))).to eq(Opinion::DISLIKE)
    end
  end

  context 'con 5, 5, 4, 4, 3, 3, 3, 2, 1 y 1 (OP2)' do
    let(:escala) { described_class.new(calificaciones(5, 5, 4, 4, 3, 3, 3, 2, 1, 1)) }

    it 'el 5 es Super Like' do
      expect(escala.opinion_de(calificacion(5))).to eq(Opinion::SUPER_LIKE)
    end

    it 'el 4 y el 3 son Like' do
      expect(escala.opinion_de(calificacion(4))).to eq(Opinion::LIKE)
      expect(escala.opinion_de(calificacion(3))).to eq(Opinion::LIKE)
    end

    it 'el 2 y el 1 son Dislike' do
      expect(escala.opinion_de(calificacion(2))).to eq(Opinion::DISLIKE)
      expect(escala.opinion_de(calificacion(1))).to eq(Opinion::DISLIKE)
    end
  end

  context 'con 5, 4, 4, 3, 3, 3, 2, 2, 1 y 1 (OP3)' do
    let(:escala) { described_class.new(calificaciones(5, 4, 4, 3, 3, 3, 2, 2, 1, 1)) }

    it 'el 5 y el 4 son Super Like' do
      expect(escala.opinion_de(calificacion(5))).to eq(Opinion::SUPER_LIKE)
      expect(escala.opinion_de(calificacion(4))).to eq(Opinion::SUPER_LIKE)
    end

    it 'el 3 es Like' do
      expect(escala.opinion_de(calificacion(3))).to eq(Opinion::LIKE)
    end

    it 'el 2 y el 1 son Dislike' do
      expect(escala.opinion_de(calificacion(2))).to eq(Opinion::DISLIKE)
      expect(escala.opinion_de(calificacion(1))).to eq(Opinion::DISLIKE)
    end
  end

  it 'con una sola calificación, es Super Like (OP8)' do
    escala = described_class.new(calificaciones(4))

    expect(escala.opinion_de(calificacion(4))).to eq(Opinion::SUPER_LIKE)
  end

  it 'con 5, 3 y 1, el 5 es Super Like, el 3 es Like y el 1 es Dislike (OP9)' do
    escala = described_class.new(calificaciones(5, 3, 1))
    expect(escala.opinion_de(calificacion(5))).to eq(Opinion::SUPER_LIKE)
    expect(escala.opinion_de(calificacion(3))).to eq(Opinion::LIKE)
    expect(escala.opinion_de(calificacion(1))).to eq(Opinion::DISLIKE)
  end

  it 'con todas iguales, todas son Super Like (OP10)' do
    escala = described_class.new(calificaciones(4, 4, 4, 4, 4))

    expect(escala.opinion_de(calificacion(4))).to eq(Opinion::SUPER_LIKE)
  end

  it 'sin calificación, la opinion es Sin definir (OP5)' do
    expect(described_class.new(calificaciones(4)).opinion_de(nil)).to eq(Opinion::SIN_DEFINIR)
  end
end
