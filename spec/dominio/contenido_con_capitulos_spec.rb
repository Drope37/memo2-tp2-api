require 'spec_helper'
require 'date'
require_relative '../../dominio/contenido_con_capitulos'
require_relative '../../dominio/miniserie'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/capitulo'
require_relative '../../dominio/capitulo_data'

describe ContenidoConCapitulos do
  it 'no puede agregar un capítulo si su tipo no define contra qué capítulos revisar el número' do
    sin_definir = Class.new(described_class)
    data = ContenidoData.new(imdb_id: 'tt1234567', titulo: 'Chernobyl', generos: ['Drama'],
                             anio: 2019, directores: ['Johan Renck'])
    contenido = sin_definir.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 10))
    capitulo_data = CapituloData.new(imdb_id: 'tt8162428', titulo: '1:23:45', anio: 2019,
                                     directores: ['Johan Renck'])
    capitulo = Capitulo.new(capitulo_data:, numero: 1, fecha_alta: Date.new(2026, 11, 10))

    expect { contenido.agregar_capitulo(capitulo) }
      .to raise_error(ComparacionDeCapitulosNoDefinidaError)
  end

  describe '#visto_por_completo?' do
    let(:chernobyl) do
      data = ContenidoData.new(imdb_id: 'tt7366338', titulo: 'Chernobyl', generos: ['Drama'],
                               anio: 2019, directores: ['Johan Renck'])
      Miniserie.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 10))
    end

    def agregar_capitulos(miniserie, cantidad)
      (1..cantidad).each do |numero|
        data = CapituloData.new(imdb_id: "tt81624#{numero}", titulo: "Capítulo #{numero}",
                                anio: 2019, directores: ['Johan Renck'])
        miniserie.agregar_capitulo(Capitulo.new(capitulo_data: data, numero:,
                                                fecha_alta: Date.new(2026, 11, 10)))
      end
    end

    it 'es verdadero si se vieron todos los capítulos' do
      agregar_capitulos(chernobyl, 2)

      expect(chernobyl.visto_por_completo? { |_capitulo| true }).to be true
    end

    it 'es falso si falta ver algún capítulo' do
      agregar_capitulos(chernobyl, 2)

      expect(chernobyl.visto_por_completo? { |capitulo| capitulo.numero == 1 }).to be false
    end

    it 'es falso si todavía no tiene capítulos' do
      expect(chernobyl.visto_por_completo? { |_capitulo| true }).to be false
    end
  end
end
