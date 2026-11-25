require 'spec_helper'
require 'date'
require_relative '../../dominio/edicion_de_contenidos'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/capitulo_data'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/miniserie'
require_relative '../../dominio/serie'
require_relative '../../dominio/capitulo'
require_relative '../../dominio/generos'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../persistencia/repositorio_generos'

describe EdicionDeContenidos do
  let(:repositorio_contenidos) { instance_double(RepositorioContenidos) }
  let(:fecha_alta) { Date.new(2026, 11, 5) }
  let(:generos) do
    repositorio_generos = instance_double(RepositorioGeneros,
                                          habilitados: ['Acción', 'Ciencia ficción', 'Drama'])
    Generos.new(repositorio_generos, repositorio_contenidos)
  end
  let(:edicion) { described_class.new(repositorio_contenidos:, generos:) }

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

        editada = edicion.editar_pelicula(pelicula_original.imdb_id, cambios)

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

        editada = edicion.editar_pelicula(pelicula_original.imdb_id, cambios)

        expect(editada).to have_attributes(cambios.merge(id: 7, imdb_id: 'tt0133093', fecha_alta:))
        expect(repositorio_contenidos).to have_received(:actualizar_contenido)
          .with(editada, campos: %i[titulo anio generos directores]).once
      end

      it 'actualiza el IMDb ID libre y conserva los demás datos' do
        editada = edicion.editar_pelicula(pelicula_original.imdb_id, { imdb_id: 'tt9999999' })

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

        expect { edicion.editar_pelicula(pelicula_original.imdb_id, { imdb_id: 'tt9999999' }) }
          .to raise_error(ImdbIdYaRegistradoError)
        expect(repositorio_contenidos).not_to have_received(:actualizar_contenido)
      end

      it 'rechaza la edición si uno de los géneros enviados no está habilitado' do
        cambios = { generos: %w[Acción Comedia] }

        expect { edicion.editar_pelicula(pelicula_original.imdb_id, cambios) }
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
        editada = edicion.editar_miniserie(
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

        expect { edicion.editar_miniserie(miniserie_original.imdb_id, cambios) }
          .to raise_error(GeneroNoConfiguradoError)
        expect(repositorio_contenidos).not_to have_received(:actualizar_contenido)
      end

      it 'rechaza un IMDb ID que ya está en el catálogo' do
        allow(repositorio_contenidos).to receive(:existe_imdb_id?)
          .with('tt9999999').and_return(true)

        expect { edicion.editar_miniserie(miniserie_original.imdb_id, { imdb_id: 'tt9999999' }) }
          .to raise_error(ImdbIdYaRegistradoError)
        expect(repositorio_contenidos).not_to have_received(:actualizar_contenido)
      end

      it 'informa que la miniserie no existe y evita la escritura' do
        allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
          .with('tt9999999').and_return(nil)

        expect { edicion.editar_miniserie('tt9999999', { titulo: 'Nuevo título' }) }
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

        editada = edicion.editar_serie(original.imdb_id, { titulo: 'Dark corregida' })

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
        editado = edicion.editar_capitulo_de_miniserie(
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
          edicion.editar_capitulo_de_miniserie(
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
        editado = edicion.editar_capitulo_de_serie(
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

        editado = edicion.editar_capitulo_de_serie(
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
          edicion.editar_capitulo_de_serie(
            contenido_original.imdb_id, 'tt9999999', { titulo: 'Nuevo título' }
          )
        end.to raise_error(CapituloInexistenteError)

        expect(repositorio_contenidos).not_to have_received(:actualizar_capitulo)
      end
    end
  end
end
