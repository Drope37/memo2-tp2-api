require 'integration_helper'
require 'date'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/capitulo_data'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/miniserie'
require_relative '../../dominio/serie'
require_relative '../../dominio/capitulo'
require_relative '../../persistencia/repositorio_contenidos'

describe 'RepositorioContenidos', :integration do
  let(:repositorio) { RepositorioContenidos.new }
  let(:fecha_alta) { Date.new(2026, 11, 10) }
  let(:matrix) do
    data = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix',
                             generos: ['Acción', 'Ciencia ficción'], anio: 1999,
                             directores: ['Lana Wachowski', 'Lilly Wachowski'])
    Pelicula.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 5))
  end
  let(:chernobyl) do
    data = ContenidoData.new(imdb_id: 'tt1234567', titulo: 'Chernobyl', generos: ['Drama'],
                             anio: 2019, directores: ['Johan Renck'])
    Miniserie.new(contenido_data: data, fecha_alta:)
  end
  let(:datos_de_dark) do
    ContenidoData.new(imdb_id: 'tt5753856', titulo: 'Dark', generos: ['Ciencia ficción'],
                      anio: 2017, directores: ['Baran bo Odar'])
  end
  let(:dark) { Serie.new(contenido_data: datos_de_dark, fecha_alta:) }
  let(:primer_capitulo) do
    data = CapituloData.new(imdb_id: 'tt8162428', titulo: '1:23:45', anio: 2019,
                            directores: ['Johan Renck'])
    Capitulo.new(capitulo_data: data, numero: 1, temporada: 1, fecha_alta:)
  end

  it 'asigna un id a la película guardada' do
    repositorio.save(matrix)

    expect(matrix.id).not_to be_nil
  end

  it 'recupera la película guardada con todos sus datos' do
    repositorio.save(matrix)

    expect(repositorio.find(matrix.id)).to have_attributes(
      imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción', 'Ciencia ficción'],
      anio: 1999, directores: ['Lana Wachowski', 'Lilly Wachowski'],
      fecha_alta: Date.new(2026, 11, 5)
    )
  end

  it 'guarda y recupera una miniserie con todos sus datos' do
    repositorio.save(chernobyl)

    expect(repositorio.find(chernobyl.id)).to have_attributes(
      imdb_id: 'tt1234567', titulo: 'Chernobyl', generos: ['Drama'], anio: 2019,
      directores: ['Johan Renck'], fecha_alta:
    )
  end

  it 'guarda y recupera una serie con todos sus datos' do
    repositorio.save(dark)

    recuperada = repositorio.find(dark.id)

    expect(recuperada).to be_a(Serie)
    expect(recuperada).to have_attributes(
      imdb_id: 'tt5753856', titulo: 'Dark', generos: ['Ciencia ficción'], anio: 2017,
      directores: ['Baran bo Odar'], fecha_alta:, capitulos: []
    )
  end

  it 'recupera todas las películas y miniseries guardadas como tipos distintos' do
    repositorio.save(matrix)
    repositorio.save(chernobyl)

    contenidos = repositorio.all

    expect(contenidos.map(&:titulo)).to contain_exactly('Matrix', 'Chernobyl')
    expect(contenidos.map(&:class)).to contain_exactly(Pelicula, Miniserie)
  end

  it 'guarda un capitulo y recupera la miniserie con el capitulo incluido' do
    repositorio.save(chernobyl)

    repositorio.guardar_capitulo(chernobyl, primer_capitulo)

    expect(repositorio.find(chernobyl.id).capitulos).to contain_exactly(
      have_attributes(imdb_id: 'tt8162428', numero: 1, titulo: '1:23:45', anio: 2019,
                      directores: ['Johan Renck'], fecha_alta:, temporada: 1)
    )
  end

  it 'actualiza el título sin cambiar el id ni la fecha de alta' do
    repositorio.save(matrix)

    datos_corregidos = ContenidoData.new(
      imdb_id: matrix.imdb_id, titulo: 'Matrix corregida',
      generos: matrix.generos, anio: matrix.anio, directores: matrix.directores
    )
    corregida = Pelicula.new(
      contenido_data: datos_corregidos, fecha_alta: matrix.fecha_alta, id: matrix.id
    )

    repositorio.actualizar_contenido(corregida, campos: [:titulo])
    expect(repositorio.find(matrix.id)).to have_attributes(
      id: matrix.id, imdb_id: matrix.imdb_id, titulo: 'Matrix corregida',
      generos: matrix.generos, anio: matrix.anio, directores: matrix.directores,
      fecha_alta: matrix.fecha_alta
    )
    actualizada = repositorio.find(matrix.id)
    expect(actualizada.fecha_alta).to eq matrix.fecha_alta
    expect(actualizada.titulo).to eq 'Matrix corregida'
  end

  it 'actualiza varios datos sin cambiar el id ni la fecha de alta' do
    repositorio.save(matrix)

    datos_corregidos = ContenidoData.new(
      imdb_id: matrix.imdb_id, titulo: 'Matrix corregida',
      generos: %w[Drama Acción], anio: 2000, directores: ['Lana Wachowski']
    )
    editada = Pelicula.new(
      contenido_data: datos_corregidos, fecha_alta: matrix.fecha_alta, id: matrix.id
    )

    repositorio.actualizar_contenido(editada, campos: %i[titulo generos anio directores])
    expect(repositorio.find(matrix.id)).to have_attributes(
      id: matrix.id, imdb_id: matrix.imdb_id, titulo: 'Matrix corregida',
      generos: %w[Drama Acción], anio: 2000, directores: ['Lana Wachowski'],
      fecha_alta: matrix.fecha_alta
    )
  end

  it 'conserva los cambios guardados por otro pedido sobre campos distintos' do
    repositorio.save(matrix)
    primera_copia = repositorio.find(matrix.id)
    segunda_copia = repositorio.find(matrix.id)

    corregida = primera_copia.con_cambios(titulo: 'Matrix corregida')
    editada = segunda_copia.con_cambios(anio: 2000)
    repositorio.actualizar_contenido(corregida, campos: [:titulo])
    recuperada = repositorio.actualizar_contenido(editada, campos: [:anio])

    expect(recuperada).to have_attributes(titulo: 'Matrix corregida', anio: 2000)
  end

  def pelicula_con_imdb_id(original, imdb_id)
    datos = ContenidoData.new(
      imdb_id:, titulo: original.titulo, generos: original.generos,
      anio: original.anio, directores: original.directores
    )
    Pelicula.new(contenido_data: datos, fecha_alta: original.fecha_alta, id: original.id)
  end

  it 'corrige el imdb id sin cambiar la identidad, los demás datos ni las fechas' do
    repositorio.save(matrix)
    fecha_creacion = DB[:contenidos].where(id: matrix.id).get(:created_on)

    repositorio.actualizar_contenido(pelicula_con_imdb_id(matrix, 'tt9999999'), campos: [:imdb_id])

    expect(repositorio.find(matrix.id)).to have_attributes(
      id: matrix.id, imdb_id: 'tt9999999', titulo: matrix.titulo,
      generos: matrix.generos, anio: matrix.anio,
      directores: matrix.directores, fecha_alta: matrix.fecha_alta
    )
    expect(repositorio.buscar_por_imdb_id('tt0133093')).to be_nil
    expect(DB[:contenidos].where(id: matrix.id).get(:created_on)).to eq fecha_creacion
  end

  it 'traslada las visualizaciones y calificaciones al nuevo imdb id' do
    repositorio.save(matrix)
    repositorio.save(chernobyl)
    juan_id = DB[:usuarios].insert(telegram_id: 1001, email: 'juan@ep3.test')
    pedro_id = DB[:usuarios].insert(telegram_id: 1002, email: 'pedro@ep3.test')
    fecha_creacion = Date.new(2026, 11, 1)
    original = matrix.imdb_id

    referencias = {
      visualizaciones: DB[:visualizaciones].insert(
        usuario_id: juan_id, imdb_id: original, created_on: fecha_creacion
      ),
      calificaciones: DB[:calificaciones].insert(
        usuario_id: pedro_id, imdb_id: original, puntaje: 4, created_on: fecha_creacion
      ),
      calificaciones_pendientes: DB[:calificaciones_pendientes].insert(
        usuario_id: juan_id, imdb_id: original, created_on: fecha_creacion
      )
    }
    otra_id = DB[:visualizaciones].insert(usuario_id: juan_id, imdb_id: chernobyl.imdb_id)

    repositorio.actualizar_contenido(pelicula_con_imdb_id(matrix, 'tt9999999'), campos: [:imdb_id])

    referencias.each do |tabla, id|
      expect(DB[tabla].first(id:)).to include(imdb_id: 'tt9999999', created_on: fecha_creacion)
      expect(DB[tabla].where(imdb_id: original).count).to eq 0
    end
    expect(DB[:visualizaciones].where(id: otra_id).get(:imdb_id)).to eq chernobyl.imdb_id
  end

  it 'actualiza el título de una miniserie sin alterar su id ni sus capítulos' do
    repositorio.save(chernobyl)
    repositorio.guardar_capitulo(chernobyl, primer_capitulo)

    capitulo_antes = DB[:capitulos].first(id: primer_capitulo.id)

    datos = ContenidoData.new(
      imdb_id: chernobyl.imdb_id, titulo: 'Chernobyl corregida',
      generos: chernobyl.generos, anio: chernobyl.anio,
      directores: chernobyl.directores
    )
    editada = Miniserie.new(
      contenido_data: datos, fecha_alta: chernobyl.fecha_alta,
      id: chernobyl.id, capitulos: [primer_capitulo]
    )

    repositorio.actualizar_contenido(editada, campos: [:titulo])

    recuperada = repositorio.find(chernobyl.id)
    expect(recuperada).to have_attributes(
      id: chernobyl.id, imdb_id: chernobyl.imdb_id, titulo: 'Chernobyl corregida',
      generos: chernobyl.generos, anio: chernobyl.anio, directores: chernobyl.directores,
      fecha_alta: chernobyl.fecha_alta
    )
    expect(recuperada.capitulos.map(&:id)).to eq [primer_capitulo.id]
    expect(DB[:capitulos].first(id: primer_capitulo.id)).to eq capitulo_antes
  end

  def registrar_referencias(imdb_id)
    usuario_id = DB[:usuarios].insert(telegram_id: 1001, email: 'ana@em8.test')
    pedro_id = DB[:usuarios].insert(telegram_id: 1002, email: 'pedro@em8.test')
    {
      visualizaciones: DB[:visualizaciones].insert(usuario_id:, imdb_id:, created_on: fecha_alta),
      calificaciones: DB[:calificaciones].insert(
        usuario_id: pedro_id, imdb_id:, puntaje: 4, created_on: fecha_alta
      ),
      calificaciones_pendientes: DB[:calificaciones_pendientes].insert(
        usuario_id:, imdb_id:, created_on: fecha_alta
      )
    }
  end

  def miniserie_con_imdb_corregido
    datos = ContenidoData.new(
      imdb_id: 'tt9999999', titulo: chernobyl.titulo, generos: chernobyl.generos,
      anio: chernobyl.anio, directores: chernobyl.directores
    )
    Miniserie.new(contenido_data: datos, fecha_alta: chernobyl.fecha_alta, id: chernobyl.id)
  end

  it 'traslada el historial al nuevo imdb id de una miniserie y conserva sus capítulos' do
    repositorio.save(chernobyl)
    repositorio.guardar_capitulo(chernobyl, primer_capitulo)
    referencias = registrar_referencias(chernobyl.imdb_id)
    fila_antes = DB[:contenidos].first(id: chernobyl.id)
    capitulo_antes = DB[:capitulos].first(id: primer_capitulo.id)

    recuperada = repositorio.actualizar_contenido(miniserie_con_imdb_corregido, campos: [:imdb_id])

    expect(recuperada).to have_attributes(
      id: chernobyl.id, imdb_id: 'tt9999999', fecha_alta: chernobyl.fecha_alta
    )
    expect(recuperada.capitulos.map(&:id)).to eq [primer_capitulo.id]
    expect(DB[:capitulos].first(id: primer_capitulo.id)).to eq capitulo_antes
    expect(DB[:contenidos].first(id: chernobyl.id)).to include(created_on: fila_antes[:created_on])
    referencias.each do |tabla, id|
      expect(DB[tabla].first(id:)).to include(imdb_id: 'tt9999999', created_on: fecha_alta)
      expect(DB[tabla].where(imdb_id: chernobyl.imdb_id)).to be_empty
    end
  end

  it 'revierte la edición de la miniserie si falla el traslado de referencias' do
    repositorio.save(chernobyl)
    referencias = registrar_referencias(chernobyl.imdb_id)
    fila_antes = DB[:contenidos].first(id: chernobyl.id)
    allow(repositorio).to receive(:actualizar_referencias).and_wrap_original do |metodo, *args|
      metodo.call(*args)
      raise 'Falló el traslado'
    end

    expect { repositorio.actualizar_contenido(miniserie_con_imdb_corregido, campos: [:imdb_id]) }
      .to raise_error(RuntimeError, 'Falló el traslado')

    expect(DB[:contenidos].first(id: chernobyl.id)).to eq fila_antes
    referencias.each do |tabla, id|
      expect(DB[tabla].first(id:)).to include(imdb_id: chernobyl.imdb_id)
      expect(DB[tabla].where(imdb_id: 'tt9999999')).to be_empty
    end
  end

  it 'traslada la visualización al cambiar el imdb id de un capítulo de serie' do
    repositorio.save(dark)
    original = repositorio.guardar_capitulo(dark, primer_capitulo)
    usuario_id = DB[:usuarios].insert(telegram_id: 1001, email: 'ana@test.com')
    visualizacion_id = DB[:visualizaciones].insert(usuario_id:, imdb_id: original.imdb_id,
                                                   created_on: fecha_alta)
    imdb_nuevo = 'tt9999999'
    editado = original.con_cambios(imdb_id: imdb_nuevo)

    repositorio.actualizar_capitulo(dark, editado)

    expect(DB[:capitulos].first(id: original.id)).to include(imdb_id: imdb_nuevo)
    expect(DB[:visualizaciones].first(id: visualizacion_id)).to include(imdb_id: imdb_nuevo)
    expect(DB[:visualizaciones].where(imdb_id: original.imdb_id)).to be_empty
  end

  describe 'existe_pelicula?' do
    it 'devuelve true si la película ya existe en el repositorio' do
      repositorio.save(matrix)

      expect(repositorio.existe_pelicula?(matrix.contenido_data)).to be true
    end

    it 'devuelve false si la película no existe en el repositorio' do
      expect(repositorio.existe_pelicula?(matrix.contenido_data)).to be false
    end

    it 'devuelve false si algun campo no coincide con el de la película guardada' do
      repositorio.save(matrix)
      otro_anio = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix',
                                    generos: ['Acción'], anio: 2002,
                                    directores: ['Lana Wachowski', 'Lilly Wachowski'])

      expect(repositorio.existe_pelicula?(otro_anio)).to be false
    end
  end

  describe 'existe_miniserie?' do
    it 'devuelve true si la miniserie ya existe en el repositorio' do
      repositorio.save(chernobyl)

      expect(repositorio.existe_miniserie?(chernobyl.contenido_data)).to be true
    end

    it 'devuelve false si la miniserie no existe en el repositorio' do
      expect(repositorio.existe_miniserie?(chernobyl.contenido_data)).to be false
    end

    it 'devuelve false si algun campo no coincide con el de la miniserie guardada' do
      repositorio.save(chernobyl)
      otro_anio = ContenidoData.new(imdb_id: 'tt1234567', titulo: 'Chernobyl',
                                    generos: ['Drama'], anio: 2020, directores: ['Johan Renck'])

      expect(repositorio.existe_miniserie?(otro_anio)).to be false
    end
  end

  describe 'existe_serie?' do
    it 'detecta una serie registrada sin confundirla con una miniserie' do
      repositorio.save(Miniserie.new(contenido_data: datos_de_dark, fecha_alta:))
      expect(repositorio.existe_serie?(datos_de_dark)).to be false

      repositorio.save(dark)
      expect(repositorio.existe_serie?(datos_de_dark)).to be true
    end
  end

  describe 'existe_imdb_id?' do
    it 'sabe si un imdb id ya está registrado' do
      repositorio.save(matrix)

      expect(repositorio.existe_imdb_id?('tt0133093')).to be true
      expect(repositorio.existe_imdb_id?('tt9999999')).to be false
    end
  end

  describe 'buscar_miniseries_por_imdb_id' do
    it 'busca solo miniseries por imdb id y devuelve todas las coincidencias' do
      otros_datos = ContenidoData.new(imdb_id: 'tt1234567', titulo: 'Otra miniserie',
                                      generos: ['Drama'], anio: 2019,
                                      directores: ['Johan Renck'])
      otra_miniserie = Miniserie.new(contenido_data: otros_datos, fecha_alta:)
      pelicula = Pelicula.new(contenido_data: chernobyl.contenido_data, fecha_alta:)
      [chernobyl, otra_miniserie, pelicula].each { |contenido| repositorio.save(contenido) }

      encontradas = repositorio.buscar_miniseries_por_imdb_id('tt1234567')

      expect(encontradas.map(&:id)).to contain_exactly(chernobyl.id, otra_miniserie.id)
      expect(repositorio.buscar_miniseries_por_imdb_id('tt0000000')).to be_empty
    end
  end

  describe 'buscar_series_por_imdb_id' do
    it 'busca series por imdb id' do
      repositorio.save(dark)
      repositorio.save(Miniserie.new(contenido_data: datos_de_dark, fecha_alta:))

      expect(repositorio.buscar_series_por_imdb_id('tt5753856').map(&:id)).to eq [dark.id]
      expect(repositorio.buscar_series_por_imdb_id('tt0000000')).to be_empty
    end
  end

  describe 'buscar_por_imdb_id' do
    it 'busca un contenido por su imdb id' do
      repositorio.save(matrix)

      expect(repositorio.buscar_por_imdb_id('tt0133093').titulo).to eq 'Matrix'
    end

    it 'no encuentra contenido si el imdb id no está cargado' do
      expect(repositorio.buscar_por_imdb_id('tt9999999')).to be_nil
    end

    it 'busca un capítulo por su imdb id' do
      repositorio.save(chernobyl)
      repositorio.guardar_capitulo(chernobyl, primer_capitulo)

      expect(repositorio.buscar_por_imdb_id('tt8162428').titulo).to eq '1:23:45'
    end

    it 'busca varios contenidos por su imdb ids' do
      repositorio.save(matrix)
      repositorio.save(chernobyl)

      encontrados = repositorio.buscar_por_imdb_ids(%w[tt0133093 tt1234567 tt9999999])

      expect(encontrados.map(&:titulo)).to contain_exactly('Matrix', 'Chernobyl')
    end
  end

  describe 'buscar_miniserie_de_un_capitulo' do
    it 'busca la miniserie a la que pertenece un capítulo' do
      repositorio.save(chernobyl)
      repositorio.guardar_capitulo(chernobyl, primer_capitulo)

      encontrada = repositorio.buscar_miniserie_de_un_capitulo('tt8162428')

      expect(encontrada).to be_a(Miniserie)
      expect(encontrada.id).to eq chernobyl.id
      expect(encontrada.capitulos.map(&:imdb_id)).to eq ['tt8162428']
    end
  end

  describe 'buscar_serie_de_un_capitulo' do
    it 'recupera la serie con sus capitulos a partir del imdb id de un capítulo' do
      repositorio.save(dark)
      repositorio.guardar_capitulo(dark, primer_capitulo)

      encontrada = repositorio.buscar_serie_de_un_capitulo('tt8162428')

      expect(encontrada).to be_a(Serie)
      expect(encontrada.id).to eq dark.id
      expect(encontrada.capitulos.map(&:imdb_id)).to eq ['tt8162428']
    end
  end

  describe 'contenidos_cargados_desde' do
    it 'devuelve los contenidos cargados desde la fecha indicada, inclusive' do
      repositorio.save(matrix)
      repositorio.save(chernobyl)

      contenidos = repositorio.contenidos_cargados_desde(Date.new(2026, 11, 10))

      expect(contenidos.map(&:titulo)).to eq ['Chernobyl']
    end

    it 'devuelve los contenidos del más reciente al más antiguo' do
      repositorio.save(matrix)
      repositorio.save(chernobyl)

      contenidos = repositorio.contenidos_cargados_desde(Date.new(2026, 11, 5))

      expect(contenidos.map(&:titulo)).to eq %w[Chernobyl Matrix]
    end
  end

  describe 'del_genero' do
    it 'devuelve los contenidos de un género' do
      repositorio.save(matrix)
      repositorio.save(chernobyl)

      expect(repositorio.del_genero('Acción').map(&:titulo)).to eq ['Matrix']
    end
  end

  describe 'buscar_por_titulo' do
    it 'busca los contenidos con el título pedido' do
      repositorio.save(matrix)
      repositorio.save(chernobyl)

      expect(repositorio.buscar_por_titulo('Matrix').map(&:imdb_id)).to eq ['tt0133093']
    end

    it 'busca los contenidos por título sin distinguir mayúsculas' do
      repositorio.save(matrix)

      expect(repositorio.buscar_por_titulo('matrix').map(&:imdb_id)).to eq ['tt0133093']
    end

    it 'no encuentra contenidos con un título incompleto' do
      repositorio.save(matrix)

      expect(repositorio.buscar_por_titulo('Matri')).to be_empty
    end
  end
end
