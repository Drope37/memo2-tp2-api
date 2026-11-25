require 'spec_helper'
require 'date'
require_relative '../../dominio/catalogo_de_contenidos'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/capitulo_data'
require_relative '../../dominio/generos'
require_relative '../../adaptadores/proveedor_de_fecha_real'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../persistencia/repositorio_generos'

describe CatalogoDeContenidos do
  let(:repositorio_contenidos) { instance_double(RepositorioContenidos) }
  let(:fecha_alta) { Date.new(2026, 11, 5) }
  let(:proveedor_de_fecha) { instance_double(ProveedorDeFechaReal, fecha_actual: fecha_alta) }

  let(:generos) do
    repositorio_generos = instance_double(RepositorioGeneros,
                                          habilitados: ['Acción', 'Ciencia ficción', 'Drama'])
    Generos.new(repositorio_generos, repositorio_contenidos)
  end

  let(:catalogo) { described_class.new(repositorio_contenidos:, proveedor_de_fecha:, generos:) }

  let(:datos_de_matrix) do
    ContenidoData.new(
      imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
      anio: 1999, directores: ['Wachowski']
    )
  end

  let(:datos_de_chernobyl) do
    ContenidoData.new(
      imdb_id: 'tt1234567', titulo: 'Chernobyl', generos: ['Drama'],
      anio: 2019, directores: ['Johan Renck']
    )
  end

  let(:datos_de_dark) do
    ContenidoData.new(
      imdb_id: 'tt5753856', titulo: 'Dark', generos: ['Ciencia ficción'],
      anio: 2017, directores: ['Baran bo Odar']
    )
  end

  describe 'alta de contenidos' do
    before do
      allow(repositorio_contenidos).to receive(:save)
      allow(repositorio_contenidos).to receive(:existe_imdb_id?).and_return(false)
    end

    describe '#cargar_pelicula' do
      before do
        allow(repositorio_contenidos).to receive(:existe_pelicula?).and_return(false)
      end

      it 'guarda la película con la fecha que devuelve el proveedor' do
        pelicula = catalogo.cargar_pelicula(datos_de_matrix)

        expect(pelicula).to be_a(Pelicula)
        expect(pelicula.fecha_alta).to eq fecha_alta
        expect(repositorio_contenidos).to have_received(:save).with(pelicula)
      end

      it 'rechaza una película con los mismos datos que otra ya registrada' do
        allow(repositorio_contenidos).to receive(:existe_pelicula?)
          .with(datos_de_matrix).and_return(true)

        expect { catalogo.cargar_pelicula(datos_de_matrix) }
          .to raise_error(PeliculaYaRegistradaError)
        expect(repositorio_contenidos).not_to have_received(:save)
      end

      it 'rechaza una película cuyo único género no está habilitado' do
        datos = ContenidoData.new(
          imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Comedia'],
          anio: 1999, directores: ['Wachowski']
        )

        expect { catalogo.cargar_pelicula(datos) }.to raise_error(GeneroNoConfiguradoError)
        expect(repositorio_contenidos).not_to have_received(:save)
      end

      it 'rechaza una película aunque solo uno de sus géneros no esté habilitado' do
        datos = ContenidoData.new(
          imdb_id: 'tt0133093', titulo: 'Matrix', generos: %w[Acción Comedia],
          anio: 1999, directores: ['Wachowski']
        )

        expect { catalogo.cargar_pelicula(datos) }.to raise_error(GeneroNoConfiguradoError)
        expect(repositorio_contenidos).not_to have_received(:save)
      end

      it 'rechaza una película si su IMDb ID ya está en el catálogo' do
        allow(repositorio_contenidos).to receive(:existe_imdb_id?)
          .with(datos_de_matrix.imdb_id).and_return(true)

        expect { catalogo.cargar_pelicula(datos_de_matrix) }.to raise_error(ImdbIdYaRegistradoError)
        expect(repositorio_contenidos).not_to have_received(:save)
      end
    end

    describe '#cargar_miniserie' do
      before do
        allow(repositorio_contenidos).to receive(:existe_miniserie?).and_return(false)
      end

      it 'guarda la miniserie con los datos recibidos' do
        miniserie = catalogo.cargar_miniserie(datos_de_chernobyl)

        expect(miniserie).to be_a(Miniserie)
        expect(miniserie.contenido_data).to eq datos_de_chernobyl
        expect(repositorio_contenidos).to have_received(:save).with(miniserie)
      end

      it 'rechaza una miniserie con un género no habilitado' do
        datos = ContenidoData.new(
          imdb_id: 'tt1234567', titulo: 'Chernobyl', generos: ['Comedia'],
          anio: 2019, directores: ['Johan Renck']
        )

        expect { catalogo.cargar_miniserie(datos) }.to raise_error(GeneroNoConfiguradoError)
        expect(repositorio_contenidos).not_to have_received(:save)
      end

      it 'rechaza una miniserie con los mismos datos que otra ya registrada' do
        allow(repositorio_contenidos).to receive(:existe_miniserie?)
          .with(datos_de_chernobyl).and_return(true)

        expect { catalogo.cargar_miniserie(datos_de_chernobyl) }
          .to raise_error(MiniserieYaRegistradaError)
        expect(repositorio_contenidos).not_to have_received(:save)
      end
    end

    describe '#cargar_serie' do
      before do
        allow(repositorio_contenidos).to receive(:existe_serie?).and_return(false)
      end

      it 'guarda la serie con los datos recibidos' do
        serie = catalogo.cargar_serie(datos_de_dark)

        expect(serie).to be_a(Serie)
        expect(serie.contenido_data).to eq datos_de_dark
        expect(repositorio_contenidos).to have_received(:save).with(serie)
      end

      it 'rechaza una serie con un género no habilitado' do
        datos = ContenidoData.new(
          imdb_id: 'tt5753856', titulo: 'Dark', generos: ['Comedia'],
          anio: 2017, directores: ['Baran bo Odar']
        )

        expect { catalogo.cargar_serie(datos) }.to raise_error(GeneroNoConfiguradoError)
        expect(repositorio_contenidos).not_to have_received(:save)
      end

      it 'rechaza una serie con los mismos datos que otra ya registrada' do
        allow(repositorio_contenidos).to receive(:existe_serie?)
          .with(datos_de_dark).and_return(true)

        expect { catalogo.cargar_serie(datos_de_dark) }.to raise_error(SerieYaRegistradaError)
        expect(repositorio_contenidos).not_to have_received(:save)
      end

      it 'rechaza una serie si su IMDb ID ya está en el catálogo' do
        allow(repositorio_contenidos).to receive(:existe_imdb_id?)
          .with(datos_de_dark.imdb_id).and_return(true)

        expect { catalogo.cargar_serie(datos_de_dark) }.to raise_error(ImdbIdYaRegistradoError)
        expect(repositorio_contenidos).not_to have_received(:save)
      end
    end
  end

  describe 'alta de capítulos' do
    before do
      allow(repositorio_contenidos).to receive(:guardar_capitulo)
    end

    describe '#cargar_capitulo_de_miniserie' do
      let(:datos_capitulo) do
        CapituloData.new(
          imdb_id: 'tt8162428', titulo: '1:23:45', anio: 2019, directores: ['Johan Renck']
        )
      end

      it 'agrega el primer capítulo a la miniserie y lo guarda con la fecha actual' do
        miniserie = Miniserie.new(contenido_data: datos_de_chernobyl, fecha_alta:)
        allow(repositorio_contenidos).to receive(:buscar_miniseries_por_imdb_id)
          .with(miniserie.imdb_id).and_return([miniserie])

        capitulo = catalogo.cargar_capitulo_de_miniserie(
          miniserie.imdb_id, datos_capitulo, numero: 1
        )

        expect(capitulo).to have_attributes(numero: 1, fecha_alta:)
        expect(miniserie.capitulos).to include(capitulo)
        expect(repositorio_contenidos).to have_received(:guardar_capitulo).with(miniserie, capitulo)
      end

      it 'rechaza el alta del capítulo si la miniserie no existe' do
        imdb_id = datos_de_chernobyl.imdb_id
        allow(repositorio_contenidos).to receive(:buscar_miniseries_por_imdb_id)
          .with(imdb_id).and_return([])

        expect { catalogo.cargar_capitulo_de_miniserie(imdb_id, datos_capitulo, numero: 1) }
          .to raise_error(ContenidoInexistenteError)
        expect(repositorio_contenidos).not_to have_received(:guardar_capitulo)
      end
    end

    describe '#cargar_capitulo_de_serie' do
      it 'agrega y guarda el primer capítulo de la temporada indicada' do
        serie = Serie.new(contenido_data: datos_de_dark, fecha_alta:)
        datos_capitulo = CapituloData.new(
          imdb_id: 'tt5753856-01x01', titulo: 'Secretos', anio: 2017,
          directores: ['Baran bo Odar']
        )
        allow(repositorio_contenidos).to receive(:buscar_series_por_imdb_id)
          .with(serie.imdb_id).and_return([serie])

        capitulo = catalogo.cargar_capitulo_de_serie(
          serie.imdb_id, datos_capitulo, numero: 1, temporada: 1
        )

        expect(capitulo).to have_attributes(numero: 1, temporada: 1, fecha_alta:)
        expect(serie.capitulos).to include(capitulo)
        expect(repositorio_contenidos).to have_received(:guardar_capitulo).with(serie, capitulo)
      end
    end
  end

  describe '#buscar' do
    it 'devuelve el contenido que corresponde al IMDb ID' do
      pelicula = Pelicula.new(contenido_data: datos_de_matrix, fecha_alta:)
      allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
        .with(pelicula.imdb_id).and_return(pelicula)

      expect(catalogo.buscar(pelicula.imdb_id)).to eq pelicula
    end

    it 'informa que el contenido no existe si el IMDb ID no está cargado' do
      allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
        .with('tt9999999').and_return(nil)

      expect { catalogo.buscar('tt9999999') }.to raise_error(ContenidoInexistenteError)
    end
  end
end
