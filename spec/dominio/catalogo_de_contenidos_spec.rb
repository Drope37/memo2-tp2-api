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

  describe 'edición de contenidos' do
    before do
      allow(repositorio_contenidos).to receive(:actualizar_contenido) { |contenido, **| contenido }
      allow(repositorio_contenidos).to receive(:existe_imdb_id?).and_return(false)
    end

    describe '#editar_pelicula' do
      let(:pelicula_original) do
        Pelicula.new(contenido_data: datos_de_matrix, fecha_alta:, id: 7)
      end

      before do
        allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
          .with(pelicula_original.imdb_id).and_return(pelicula_original)
      end

      it 'actualiza únicamente el título cuando ese es el único campo enviado' do
        cambios = { titulo: 'Matrix corregida' }

        editada = catalogo.editar_pelicula(pelicula_original.imdb_id, cambios)

        expect(editada).to have_attributes(
          id: 7, imdb_id: 'tt0133093', titulo: 'Matrix corregida',
          anio: 1999, generos: ['Acción'], directores: ['Wachowski'], fecha_alta:
        )
        expect(repositorio_contenidos).to have_received(:actualizar_contenido)
          .with(editada, campos: [:titulo]).once
      end

      it 'actualiza el título, el año, los géneros y los directores en una edición' do
        cambios = {
          titulo: 'Matrix corregida', anio: 2000, generos: ['Acción', 'Ciencia ficción'],
          directores: ['Lana Wachowski', 'Lilly Wachowski']
        }

        editada = catalogo.editar_pelicula(pelicula_original.imdb_id, cambios)

        expect(editada).to have_attributes(cambios.merge(id: 7, imdb_id: 'tt0133093', fecha_alta:))
        expect(repositorio_contenidos).to have_received(:actualizar_contenido)
          .with(editada, campos: %i[titulo anio generos directores]).once
      end

      it 'actualiza el IMDb ID libre y conserva los demás datos' do
        editada = catalogo.editar_pelicula(pelicula_original.imdb_id, { imdb_id: 'tt9999999' })

        expect(editada).to have_attributes(
          id: 7, imdb_id: 'tt9999999', titulo: 'Matrix',
          anio: 1999, generos: ['Acción'], directores: ['Wachowski'], fecha_alta:
        )
        expect(repositorio_contenidos).to have_received(:actualizar_contenido)
          .with(editada, campos: [:imdb_id]).once
      end

      it 'rechaza un IMDb ID que ya está en el catálogo' do
        allow(repositorio_contenidos).to receive(:existe_imdb_id?)
          .with('tt9999999').and_return(true)

        expect { catalogo.editar_pelicula(pelicula_original.imdb_id, { imdb_id: 'tt9999999' }) }
          .to raise_error(ImdbIdYaRegistradoError)
        expect(repositorio_contenidos).not_to have_received(:actualizar_contenido)
      end

      it 'rechaza la edición si uno de los géneros enviados no está habilitado' do
        cambios = { generos: %w[Acción Comedia] }

        expect { catalogo.editar_pelicula(pelicula_original.imdb_id, cambios) }
          .to raise_error(GeneroNoConfiguradoError)
        expect(repositorio_contenidos).not_to have_received(:actualizar_contenido)
      end
    end

    describe '#editar_miniserie' do
      let(:capitulo_original) do
        datos = CapituloData.new(
          imdb_id: 'tt8162428', titulo: '1:23:45', anio: 2019, directores: ['Johan Renck']
        )
        Capitulo.new(capitulo_data: datos, numero: 1, fecha_alta:, id: 11)
      end

      let(:miniserie_original) do
        Miniserie.new(
          contenido_data: datos_de_chernobyl, fecha_alta:, id: 7, capitulos: [capitulo_original]
        )
      end

      before do
        allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
          .with(miniserie_original.imdb_id).and_return(miniserie_original)
      end

      it 'corrige el título y conserva los demás datos y sus capítulos' do
        editada = catalogo.editar_miniserie(
          miniserie_original.imdb_id, { titulo: 'Chernobyl corregida' }
        )

        expect(editada).to have_attributes(
          id: 7, imdb_id: 'tt1234567', titulo: 'Chernobyl corregida',
          anio: 2019, generos: ['Drama'], directores: ['Johan Renck'],
          fecha_alta:, capitulos: [capitulo_original]
        )
        expect(repositorio_contenidos).to have_received(:actualizar_contenido)
          .with(editada, campos: [:titulo]).once
      end

      it 'rechaza la edición si uno de los géneros enviados no está habilitado' do
        cambios = { generos: %w[Drama Comedia] }

        expect { catalogo.editar_miniserie(miniserie_original.imdb_id, cambios) }
          .to raise_error(GeneroNoConfiguradoError)
        expect(repositorio_contenidos).not_to have_received(:actualizar_contenido)
      end

      it 'rechaza un IMDb ID que ya está en el catálogo' do
        allow(repositorio_contenidos).to receive(:existe_imdb_id?)
          .with('tt9999999').and_return(true)

        expect { catalogo.editar_miniserie(miniserie_original.imdb_id, { imdb_id: 'tt9999999' }) }
          .to raise_error(ImdbIdYaRegistradoError)
        expect(repositorio_contenidos).not_to have_received(:actualizar_contenido)
      end

      it 'informa que la miniserie no existe y evita la escritura' do
        allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
          .with('tt9999999').and_return(nil)

        expect { catalogo.editar_miniserie('tt9999999', { titulo: 'Nuevo título' }) }
          .to raise_error(ContenidoInexistenteError)
        expect(repositorio_contenidos).not_to have_received(:actualizar_contenido)
      end
    end

    describe '#editar_serie' do
      it 'corrige el título y conserva los demás datos y sus capítulos' do
        datos_capitulo = CapituloData.new(
          imdb_id: 'tt5753903', titulo: 'Capítulo 1', anio: 2016, directores: ['Baran Odar']
        )
        capitulo = Capitulo.new(capitulo_data: datos_capitulo, numero: 1, fecha_alta:, id: 11)
        original = Serie.new(
          contenido_data: datos_de_dark, fecha_alta:, id: 7, capitulos: [capitulo]
        )
        allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
          .with(original.imdb_id).and_return(original)

        editada = catalogo.editar_serie(original.imdb_id, { titulo: 'Dark corregida' })

        expect(editada).to have_attributes(
          id: 7, imdb_id: 'tt5753856', titulo: 'Dark corregida',
          anio: 2017, generos: ['Ciencia ficción'], directores: ['Baran bo Odar'],
          fecha_alta:, capitulos: [capitulo]
        )
        expect(repositorio_contenidos).to have_received(:actualizar_contenido)
          .with(editada, campos: [:titulo]).once
      end
    end
  end

  describe 'edición de capítulos' do
    let(:capitulo_original) do
      Capitulo.new(capitulo_data: datos_capitulo, numero: 1, temporada:, fecha_alta:, id: 11)
    end

    before do
      allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
        .with(contenido_original.imdb_id).and_return(contenido_original)
      allow(repositorio_contenidos).to receive(:actualizar_capitulo) { |_, capitulo| capitulo }
    end

    describe '#editar_capitulo_de_miniserie' do
      let(:temporada) { 1 }

      let(:datos_capitulo) do
        CapituloData.new(
          imdb_id: 'tt8162428', titulo: '1:23:45', anio: 2019, directores: ['Johan Renck']
        )
      end

      let(:contenido_original) do
        Miniserie.new(
          contenido_data: datos_de_chernobyl, fecha_alta:, id: 7, capitulos: [capitulo_original]
        )
      end

      it 'corrige el título y guarda el capítulo con los demás datos intactos' do
        editado = catalogo.editar_capitulo_de_miniserie(
          contenido_original.imdb_id, capitulo_original.imdb_id, { titulo: '1:23:45 corregido' }
        )

        expect(editado).to have_attributes(
          id: 11, imdb_id: 'tt8162428', titulo: '1:23:45 corregido', numero: 1, temporada: 1,
          anio: 2019, directores: ['Johan Renck'], fecha_alta:
        )
        expect(repositorio_contenidos).to have_received(:actualizar_capitulo)
          .with(contenido_original, editado).once
      end

      it 'rechaza el cambio de número y conserva el capítulo original' do
        expect do
          catalogo.editar_capitulo_de_miniserie(
            contenido_original.imdb_id, capitulo_original.imdb_id, { numero: 2 }
          )
        end.to raise_error(NumeroDeCapituloNoEditableError)

        expect(repositorio_contenidos).not_to have_received(:actualizar_capitulo)
        expect(capitulo_original.numero).to eq 1
      end
    end

    describe '#editar_capitulo_de_serie' do
      let(:temporada) { 2 }

      let(:datos_capitulo) do
        CapituloData.new(
          imdb_id: 'tt5753903', titulo: 'Capítulo 1', anio: 2017, directores: ['Baran bo Odar']
        )
      end

      let(:contenido_original) do
        Serie.new(contenido_data: datos_de_dark, fecha_alta:, id: 7, capitulos: [capitulo_original])
      end

      it 'corrige el título y guarda el capítulo en la misma serie y temporada' do
        editado = catalogo.editar_capitulo_de_serie(
          contenido_original.imdb_id, capitulo_original.imdb_id, { titulo: 'Secretos' }
        )

        expect(editado).to have_attributes(
          id: 11, imdb_id: 'tt5753903', titulo: 'Secretos', numero: 1, temporada: 2,
          anio: 2017, directores: ['Baran bo Odar'], fecha_alta:
        )
        expect(repositorio_contenidos).to have_received(:actualizar_capitulo)
          .with(contenido_original, editado).once
      end

      it 'corrige el imdb_id y conserva el id y la temporada del capítulo' do
        imdb_id_nuevo = 'tt5753904'
        allow(repositorio_contenidos).to receive(:existe_imdb_id?)
          .with(imdb_id_nuevo).and_return(false)

        editado = catalogo.editar_capitulo_de_serie(
          contenido_original.imdb_id, capitulo_original.imdb_id, { imdb_id: imdb_id_nuevo }
        )

        expect(editado).to have_attributes(
          id: 11, imdb_id: imdb_id_nuevo, titulo: 'Capítulo 1', numero: 1, temporada: 2,
          anio: 2017, directores: ['Baran bo Odar'], fecha_alta:
        )
        expect(repositorio_contenidos).to have_received(:existe_imdb_id?).with(imdb_id_nuevo)
        expect(repositorio_contenidos).to have_received(:actualizar_capitulo)
          .with(contenido_original, editado).once
      end

      it 'rechaza editar un capitulo que no pertenece a la serie' do
        expect do
          catalogo.editar_capitulo_de_serie(
            contenido_original.imdb_id, 'tt9999999', { titulo: 'Nuevo título' }
          )
        end.to raise_error(CapituloInexistenteError)

        expect(repositorio_contenidos).not_to have_received(:actualizar_capitulo)
      end
    end
  end
end
