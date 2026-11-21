require 'spec_helper'
require 'date'
require_relative '../../dominio/catalogo_de_contenidos'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/capitulo_data'
require_relative '../../adaptadores/proveedor_de_fecha_real'
require_relative '../../persistencia/repositorio_contenidos'

describe CatalogoDeContenidos do
  let(:repositorio_contenidos) do
    instance_double(RepositorioContenidos, save: nil, guardar_capitulo: nil,
                                           existe_pelicula?: false, existe_miniserie?: false,
                                           existe_serie?: false, existe_imdb_id?: false)
  end
  let(:proveedor_de_fecha) do
    instance_double(ProveedorDeFechaReal, fecha_actual: Date.new(2026, 11, 5))
  end
  let(:catalogo) do
    described_class.new(repositorio_contenidos:, proveedor_de_fecha:,
                        generos: ['Acción', 'Ciencia ficción', 'Drama'])
  end
  let(:data_de_matrix) do
    ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                      anio: 1999, directores: ['Wachowski'])
  end
  let(:data_de_chernobyl) do
    ContenidoData.new(imdb_id: 'tt1234567', titulo: 'Chernobyl', generos: ['Drama'], anio: 2019,
                      directores: ['Johan Renck'])
  end
  let(:data_de_dark) do
    ContenidoData.new(imdb_id: 'tt5753856', titulo: 'Dark', generos: ['Ciencia ficción'],
                      anio: 2017, directores: ['Baran bo Odar'])
  end

  it 'guarda una película con la fecha actual' do
    pelicula = catalogo.cargar_pelicula(data_de_matrix)

    expect(pelicula).to be_a(Pelicula)
    expect(pelicula.fecha_alta).to eq Date.new(2026, 11, 5)
    expect(repositorio_contenidos).to have_received(:save).with(pelicula)
  end

  it 'rechaza una película ya registrada' do
    allow(repositorio_contenidos).to receive(:existe_pelicula?)
      .with(data_de_matrix).and_return(true)

    expect { catalogo.cargar_pelicula(data_de_matrix) }.to raise_error(PeliculaYaRegistradaError)
    expect(repositorio_contenidos).not_to have_received(:save)
  end

  it 'rechaza una película con un género no habilitado' do
    datos = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Comedia'],
                              anio: 1999, directores: ['Wachowski'])

    expect { catalogo.cargar_pelicula(datos) }.to raise_error(GeneroNoConfiguradoError)
    expect(repositorio_contenidos).not_to have_received(:save)
  end

  it 'rechaza una película si uno de sus géneros no está habilitado' do
    datos = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: %w[Acción Comedia],
                              anio: 1999, directores: ['Wachowski'])

    expect { catalogo.cargar_pelicula(datos) }.to raise_error(GeneroNoConfiguradoError)
    expect(repositorio_contenidos).not_to have_received(:save)
  end

  it 'guarda una miniserie con sus datos' do
    miniserie = catalogo.cargar_miniserie(data_de_chernobyl)

    expect(miniserie).to be_a(Miniserie)
    expect(miniserie.contenido_data).to eq data_de_chernobyl
    expect(repositorio_contenidos).to have_received(:save).with(miniserie)
  end

  it 'rechaza una miniserie con un género no habilitado' do
    datos = ContenidoData.new(imdb_id: 'tt1234567', titulo: 'Chernobyl', generos: ['Comedia'],
                              anio: 2019, directores: ['Johan Renck'])

    expect { catalogo.cargar_miniserie(datos) }.to raise_error(GeneroNoConfiguradoError)
    expect(repositorio_contenidos).not_to have_received(:save)
  end

  it 'rechaza una miniserie ya registrada' do
    allow(repositorio_contenidos).to receive(:existe_miniserie?)
      .with(data_de_chernobyl).and_return(true)

    expect { catalogo.cargar_miniserie(data_de_chernobyl) }
      .to raise_error(MiniserieYaRegistradaError)
    expect(repositorio_contenidos).not_to have_received(:save)
  end

  it 'carga el primer capítulo de una miniserie existente' do
    miniserie = Miniserie.new(contenido_data: data_de_chernobyl, fecha_alta: Date.new(2026, 11, 5))
    datos = CapituloData.new(imdb_id: 'tt8162428', titulo: '1:23:45', anio: 2019,
                             directores: ['Johan Renck'])
    allow(repositorio_contenidos).to receive(:buscar_miniseries_por_imdb_id)
      .with(data_de_chernobyl.imdb_id).and_return([miniserie])

    capitulo = catalogo.cargar_capitulo_de_miniserie(data_de_chernobyl.imdb_id, datos, numero: 1)

    expect(capitulo).to have_attributes(numero: 1, fecha_alta: Date.new(2026, 11, 5))
    expect(miniserie.capitulos).to include(capitulo)
    expect(repositorio_contenidos).to have_received(:guardar_capitulo).with(miniserie, capitulo)
  end

  it 'rechaza un capítulo si la miniserie no existe' do
    datos = CapituloData.new(imdb_id: 'tt8162428', titulo: '1:23:45', anio: 2019,
                             directores: ['Johan Renck'])
    allow(repositorio_contenidos).to receive(:buscar_miniseries_por_imdb_id)
      .with(data_de_chernobyl.imdb_id).and_return([])

    expect { catalogo.cargar_capitulo_de_miniserie(data_de_chernobyl.imdb_id, datos, numero: 1) }
      .to raise_error(ContenidoInexistenteError)
    expect(repositorio_contenidos).not_to have_received(:guardar_capitulo)
  end

  it 'guarda una serie con sus datos' do
    serie = catalogo.cargar_serie(data_de_dark)

    expect(serie).to be_a(Serie)
    expect(serie.contenido_data).to eq data_de_dark
    expect(repositorio_contenidos).to have_received(:save).with(serie)
  end

  it 'rechaza una serie con un género no habilitado' do
    datos = ContenidoData.new(imdb_id: 'tt5753856', titulo: 'Dark', generos: ['Comedia'],
                              anio: 2017, directores: ['Baran bo Odar'])

    expect { catalogo.cargar_serie(datos) }.to raise_error(GeneroNoConfiguradoError)
    expect(repositorio_contenidos).not_to have_received(:save)
  end

  it 'rechaza una serie ya registrada' do
    allow(repositorio_contenidos).to receive(:existe_serie?).with(data_de_dark).and_return(true)

    expect { catalogo.cargar_serie(data_de_dark) }.to raise_error(SerieYaRegistradaError)
    expect(repositorio_contenidos).not_to have_received(:save)
  end

  it 'carga el primer capítulo de una serie en la temporada 1' do
    serie = Serie.new(contenido_data: data_de_dark, fecha_alta: Date.new(2026, 11, 5))
    datos = CapituloData.new(imdb_id: 'tt5753856-01x01', titulo: 'Secretos', anio: 2017,
                             directores: ['Baran bo Odar'])
    allow(repositorio_contenidos).to receive(:buscar_series_por_imdb_id)
      .with(data_de_dark.imdb_id).and_return([serie])

    capitulo = catalogo.cargar_capitulo_de_serie(data_de_dark.imdb_id, datos,
                                                 numero: 1, temporada: 1)

    expect(capitulo).to have_attributes(numero: 1, temporada: 1, fecha_alta: Date.new(2026, 11, 5))
    expect(serie.capitulos).to include(capitulo)
    expect(repositorio_contenidos).to have_received(:guardar_capitulo).with(serie, capitulo)
  end

  it 'rechaza una película con un imdb id ya registrado' do
    allow(repositorio_contenidos).to receive(:existe_imdb_id?)
      .with(data_de_matrix.imdb_id).and_return(true)

    expect { catalogo.cargar_pelicula(data_de_matrix) }.to raise_error(ImdbIdYaRegistradoError)
    expect(repositorio_contenidos).not_to have_received(:save)
  end

  it 'rechaza una serie con un imdb id ya registrado' do
    allow(repositorio_contenidos).to receive(:existe_imdb_id?)
      .with(data_de_dark.imdb_id).and_return(true)

    expect { catalogo.cargar_serie(data_de_dark) }.to raise_error(ImdbIdYaRegistradoError)
    expect(repositorio_contenidos).not_to have_received(:save)
  end

  it 'busca un contenido por su imdb id' do
    matrix = Pelicula.new(contenido_data: data_de_matrix, fecha_alta: Date.new(2026, 11, 5))
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id).with('tt0133093')
                                                                 .and_return(matrix)

    expect(catalogo.buscar('tt0133093')).to eq matrix
  end

  it 'rechaza buscar un contenido que no está cargado' do
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id).with('tt9999999').and_return(nil)

    expect { catalogo.buscar('tt9999999') }.to raise_error(ContenidoInexistenteError)
  end

  it 'edita el titulo de una película y conserva los demás datos' do
    datos = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrx', generos: ['Acción'],
                              anio: 1999, directores: ['Wachowski'])
    original = Pelicula.new(contenido_data: datos, fecha_alta: Date.new(2026, 11, 5))
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
      .with('tt0133093').and_return(original)

    expect(repositorio_contenidos).to receive(:actualizar_contenido) do |editada, campos:|
      expect(campos).to eq [:titulo]
      expect(editada).to have_attributes(imdb_id: 'tt0133093', titulo: 'Matrix',
                                         anio: 1999, generos: ['Acción'],
                                         directores: ['Wachowski'],
                                         fecha_alta: Date.new(2026, 11, 5))
    end

    catalogo.editar_pelicula('tt0133093', { titulo: 'Matrix' })
  end

  it 'edita varios campos de una película y conserva los demás datos' do
    datos = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrx', generos: ['Acción'],
                              anio: 1998, directores: ['Wachowski'])
    original = Pelicula.new(id: 7, contenido_data: datos, fecha_alta: Date.new(2026, 11, 5))
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
      .with('tt0133093').and_return(original)

    expect(repositorio_contenidos).to receive(:actualizar_contenido).with(
      have_attributes(
        id: 7, imdb_id: 'tt0133093', titulo: 'Matrix', anio: 1999,
        generos: ['Acción', 'Ciencia ficción'],
        directores: ['Lana Wachowski', 'Lilly Wachowski'],
        fecha_alta: Date.new(2026, 11, 5)
      ),
      campos: %i[titulo anio generos directores]
    )

    catalogo.editar_pelicula(
      'tt0133093',
      titulo: 'Matrix', anio: 1999,
      generos: ['Acción', 'Ciencia ficción'],
      directores: ['Lana Wachowski', 'Lilly Wachowski']
    )
  end

  it 'edita el imdb id de una película y conserva los demás datos' do
    original = Pelicula.new(contenido_data: data_de_matrix, fecha_alta: Date.new(2026, 11, 5))
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
      .with('tt0133093').and_return(original)

    expect(repositorio_contenidos).to receive(:actualizar_contenido).with(
      have_attributes(
        imdb_id: 'tt9999999', titulo: 'Matrix', anio: 1999, generos: ['Acción'],
        directores: ['Wachowski'], fecha_alta: Date.new(2026, 11, 5)
      ),
      campos: [:imdb_id]
    )

    catalogo.editar_pelicula('tt0133093', { imdb_id: 'tt9999999' })
  end

  it 'rechaza cambiar el imdb id de una película a uno ya registrado' do
    original = Pelicula.new(contenido_data: data_de_matrix, fecha_alta: Date.new(2026, 11, 5),
                            id: 7)
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
      .with('tt0133093').and_return(original)
    allow(repositorio_contenidos).to receive(:existe_imdb_id?)
      .with('tt9999999').and_return(true)

    expect { catalogo.editar_pelicula('tt0133093', { imdb_id: 'tt9999999' }) }
      .to raise_error(ImdbIdYaRegistradoError)
  end

  it 'rechaza editar la película si uno de los géneros no está habilitado' do
    original = Pelicula.new(contenido_data: data_de_matrix, fecha_alta: Date.new(2026, 11, 5))
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
      .with('tt0133093').and_return(original)
    expect(repositorio_contenidos).not_to receive(:actualizar_contenido)

    expect { catalogo.editar_pelicula('tt0133093', { generos: %w[Acción Comedia] }) }
      .to raise_error(GeneroNoConfiguradoError)
  end

  it 'corrige el título de una miniserie y conserva su capitulo' do
    fecha_alta = Date.new(2026, 11, 5)
    datos_capitulo = CapituloData.new(imdb_id: 'tt8162428', titulo: '1:23:45', anio: 2019,
                                      directores: ['Johan Renck'])
    capitulo = Capitulo.new(capitulo_data: datos_capitulo, numero: 1, temporada: 1, fecha_alta:,
                            id: 11)
    miniserie_original = Miniserie.new(contenido_data: data_de_chernobyl, fecha_alta:,
                                       capitulos: [capitulo], id: 7)

    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
      .with(miniserie_original.imdb_id).and_return(miniserie_original)

    expect(repositorio_contenidos).to receive(:actualizar_contenido).with(
      have_attributes(
        id: 7, imdb_id: miniserie_original.imdb_id, titulo: 'Chernobyl corregida',
        anio: miniserie_original.anio, generos: miniserie_original.generos,
        directores: miniserie_original.directores, fecha_alta: miniserie_original.fecha_alta,
        capitulos: [capitulo]
      ),
      campos: [:titulo]
    ) { |editada, **| editada }

    miniserie_editada = catalogo.editar_miniserie(miniserie_original.imdb_id,
                                                  { titulo: 'Chernobyl corregida' })
    expect(miniserie_editada.titulo).to eq 'Chernobyl corregida'
    expect(miniserie_editada.capitulos).to eq [capitulo]
  end

  it 'rechaza cambiar un género si no esta habilitado' do
    original = Miniserie.new(contenido_data: data_de_chernobyl, fecha_alta: Date.new(2026, 11, 5),
                             id: 7)
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
      .with(original.imdb_id).and_return(original)
    expect(repositorio_contenidos).not_to receive(:actualizar_contenido)

    expect do
      catalogo.editar_miniserie(original.imdb_id, { generos: %w[Drama Comedia] })
    end.to raise_error(GeneroNoConfiguradoError)
  end

  context 'al editar un capítulo de una miniserie' do
    let(:fecha_alta) { Date.new(2026, 11, 5) }

    let(:capitulo_original) do
      datos = CapituloData.new(
        imdb_id: 'tt8162428', titulo: '1:23:45', anio: 2019,
        directores: ['Johan Renck']
      )
      Capitulo.new(capitulo_data: datos, numero: 1, temporada: 1,
                   fecha_alta:, id: 11)
    end

    let(:miniserie_original) do
      Miniserie.new(contenido_data: data_de_chernobyl, fecha_alta:,
                    capitulos: [capitulo_original], id: 7)
    end

    before do
      allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
        .with(miniserie_original.imdb_id).and_return(miniserie_original)
    end

    it 'corrige el título y conserva los demás datos' do
      expect(repositorio_contenidos).to receive(:actualizar_capitulo).with(
        miniserie_original,
        have_attributes(
          id: 11, imdb_id: capitulo_original.imdb_id, titulo: '1:23:45 corregido',
          numero: capitulo_original.numero, temporada: capitulo_original.temporada,
          anio: capitulo_original.anio, directores: capitulo_original.directores,
          fecha_alta: capitulo_original.fecha_alta
        )
      ) { |_, editado| editado }

      editado = catalogo.editar_capitulo_de_miniserie(
        miniserie_original.imdb_id,
        capitulo_original.imdb_id,
        { titulo: '1:23:45 corregido' }
      )

      expect(editado.titulo).to eq '1:23:45 corregido'
    end

    it 'rechaza cambiar el número y no guarda el capítulo' do
      expect(repositorio_contenidos).not_to receive(:actualizar_capitulo)

      expect do
        catalogo.editar_capitulo_de_miniserie(
          miniserie_original.imdb_id, capitulo_original.imdb_id, { numero: 2 }
        )
      end.to raise_error(NumeroDeCapituloNoEditableError)

      expect(capitulo_original.numero).to eq 1
    end
  end

  it 'rechaza editar una miniserie con un imdb id ya registrado' do
    original = Miniserie.new(contenido_data: data_de_chernobyl, fecha_alta: Date.new(2026, 11, 5),
                             id: 7)
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
      .with(original.imdb_id).and_return(original)
    allow(repositorio_contenidos).to receive(:existe_imdb_id?)
      .with('tt9999999').and_return(true)
    expect(repositorio_contenidos).not_to receive(:actualizar_contenido)

    expect do
      catalogo.editar_miniserie(original.imdb_id, { imdb_id: 'tt9999999' })
    end.to raise_error(ImdbIdYaRegistradoError)
  end

  it 'rechaza editar una miniserie inexistente sin guardar cambios' do
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
      .with('tt9999999').and_return(nil)
    expect(repositorio_contenidos).not_to receive(:actualizar_contenido)

    expect do
      catalogo.editar_miniserie('tt9999999', { titulo: 'Nuevo título' })
    end.to raise_error(ContenidoInexistenteError)
  end

  it 'corrige el título de una serie y conserva sus demas datos y capítulos' do
    fecha_alta = Date.new(2026, 11, 5)
    datos_capitulo = CapituloData.new(imdb_id: 'tt5753903', titulo: 'Capítulo 1', anio: 2016,
                                      directores: ['Baran Odar'])
    capitulo = Capitulo.new(capitulo_data: datos_capitulo, numero: 1, temporada: 1,
                            fecha_alta:, id: 11)
    serie_original = Serie.new(contenido_data: data_de_dark, fecha_alta:,
                               capitulos: [capitulo], id: 7)

    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
      .with(serie_original.imdb_id).and_return(serie_original)

    expect(repositorio_contenidos).to receive(:actualizar_contenido).with(
      have_attributes(
        id: 7, imdb_id: serie_original.imdb_id, titulo: 'Dark corregida',
        anio: serie_original.anio, generos: serie_original.generos,
        directores: serie_original.directores, fecha_alta: serie_original.fecha_alta,
        capitulos: [capitulo]
      ),
      campos: [:titulo]
    ) { |editada, **| editada }

    serie_editada = catalogo.editar_serie(serie_original.imdb_id,
                                          { titulo: 'Dark corregida' })
    expect(serie_editada.titulo).to eq 'Dark corregida'
    expect(serie_editada.capitulos).to eq [capitulo]
  end

  context 'al editar un capítulo de una serie' do
    let(:fecha_alta) { Date.new(2026, 11, 5) }

    let(:capitulo_original) do
      datos = CapituloData.new(
        imdb_id: 'tt5753903', titulo: 'Capítulo 1', anio: 2017,
        directores: ['Baran bo Odar']
      )
      Capitulo.new(capitulo_data: datos, numero: 1, temporada: 2, fecha_alta:, id: 11)
    end

    let(:serie_original) do
      Serie.new(contenido_data: data_de_dark, fecha_alta:, id: 7, capitulos: [capitulo_original])
    end

    before do
      allow(repositorio_contenidos).to receive(:buscar_por_imdb_id)
        .with(serie_original.imdb_id).and_return(serie_original)
    end

    it 'corrige el título y conserva la identidad y la temporada del capítulo' do
      expect(repositorio_contenidos).to receive(:actualizar_capitulo).with(
        serie_original,
        have_attributes(
          id: 11, imdb_id: 'tt5753903', titulo: 'Secretos', numero: 1,
          temporada: 2, anio: 2017, directores: ['Baran bo Odar'], fecha_alta:
        )
      ) { |_, editado| editado }

      editado = catalogo.editar_capitulo_de_serie(
        serie_original.imdb_id, capitulo_original.imdb_id, { titulo: 'Secretos' }
      )
      expect(editado.titulo).to eq 'Secretos'
    end
  end
end
