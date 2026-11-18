require 'integration_helper'
require 'date'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/pelicula'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../dominio/miniserie'
require_relative '../../dominio/capitulo'
require_relative '../../dominio/serie'

describe 'RepositorioContenidos', :integration do
  let(:repositorio) { RepositorioContenidos.new }
  let(:matrix) do
    data = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix',
                             generos: ['Acción', 'Ciencia ficción'], anio: 1999,
                             directores: ['Lana Wachowski', 'Lilly Wachowski'])
    Pelicula.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 5))
  end
  let(:chernobyl_miniserie) do
    data = ContenidoData.new(imdb_id: 'tt1234567', titulo: 'Chernobyl',
                             generos: ['Drama'], anio: 2019,
                             directores: ['Johan Renck'])
    Miniserie.new(contenido_data: data, fecha_alta: Date.new(2026, 11, 10))
  end

  it 'asigna un id a la película guardada' do
    repositorio.save(matrix)
    expect(matrix.id).not_to be_nil
  end

  it 'recupera la película guardada con todos sus datos' do
    repositorio.save(matrix)
    recuperada = repositorio.find(matrix.id)
    expect([recuperada.imdb_id, recuperada.titulo, recuperada.generos, recuperada.anio,
            recuperada.directores, recuperada.fecha_alta])
      .to eq ['tt0133093', 'Matrix', ['Acción', 'Ciencia ficción'], 1999,
              ['Lana Wachowski', 'Lilly Wachowski'], Date.new(2026, 11, 5)]
  end

  it 'guarda y recupera una miniserie con todos sus datos' do
    repositorio.save(chernobyl_miniserie)
    recuperada = repositorio.find(chernobyl_miniserie.id)
    expect([recuperada.imdb_id, recuperada.titulo, recuperada.generos, recuperada.anio,
            recuperada.directores, recuperada.fecha_alta])
      .to eq ['tt1234567', 'Chernobyl', ['Drama'], 2019,
              ['Johan Renck'], Date.new(2026, 11, 10)]
  end

  it 'recupera todas las películas y miniseries guardadas como tipos distintos' do
    repositorio.save(matrix)
    repositorio.save(chernobyl_miniserie)
    contenidos = repositorio.all
    expect(contenidos.size).to eq 2
    expect(contenidos.map(&:titulo)).to include('Matrix', 'Chernobyl')
    expect(contenidos.map(&:class)).to include(Pelicula, Miniserie)
  end

  it 'guarda un capitulo y recupera la miniserie con el capitulo incluido' do
    repositorio.save(chernobyl_miniserie)
    capitulo_data = CapituloData.new(imdb_id: 'tt8162428', titulo: '1:23:45',
                                     anio: 2019, directores: ['Johan Renck'])
    capitulo = Capitulo.new(capitulo_data:, numero: 1, fecha_alta: Date.new(2026, 11, 10))

    repositorio.guardar_capitulo(chernobyl_miniserie, capitulo)

    recuperada = repositorio.find(chernobyl_miniserie.id)
    expect(recuperada.capitulos.size).to eq 1
    expect(recuperada.capitulos.first).to have_attributes(
      imdb_id: 'tt8162428',
      numero: 1,
      titulo: '1:23:45',
      anio: 2019,
      directores: ['Johan Renck'],
      fecha_alta: Date.new(2026, 11, 10),
      temporada: 1
    )
  end

  it 'guarda y recupera una serie con todos sus datos' do
    datos = ContenidoData.new(
      imdb_id: 'tt5753856',
      titulo: 'Dark',
      generos: ['Ciencia ficción'],
      anio: 2017,
      directores: ['Baran bo Odar']
    )
    serie = Serie.new(contenido_data: datos, fecha_alta: Date.new(2026, 11, 10))

    repositorio.save(serie)
    recuperada = repositorio.find(serie.id)

    expect(recuperada).to be_a(Serie)
    expect(recuperada).to have_attributes(
      imdb_id: 'tt5753856',
      titulo: 'Dark',
      generos: ['Ciencia ficción'],
      anio: 2017,
      directores: ['Baran bo Odar'],
      fecha_alta: Date.new(2026, 11, 10),
      capitulos: []
    )
  end

  it 'detecta una serie registrada sin confundirla con una miniserie' do
    datos = ContenidoData.new(
      imdb_id: 'tt5753856', titulo: 'Dark', generos: ['Ciencia ficción'],
      anio: 2017, directores: ['Baran bo Odar']
    )
    fecha = Date.new(2026, 11, 10)

    repositorio.save(Miniserie.new(contenido_data: datos, fecha_alta: fecha))
    expect(repositorio.existe_serie?(datos)).to be false

    repositorio.save(Serie.new(contenido_data: datos, fecha_alta: fecha))
    expect(repositorio.existe_serie?(datos)).to be true
  end

  describe 'buscar_miniserie_por_data' do
    it 'busca una miniserie por todos sus datos' do
      repositorio.save(chernobyl_miniserie)

      otros_datos = ContenidoData.new(
        imdb_id: chernobyl_miniserie.imdb_id,
        titulo: 'Otra miniserie',
        generos: chernobyl_miniserie.generos,
        anio: chernobyl_miniserie.anio,
        directores: chernobyl_miniserie.directores
      )

      encontrada = repositorio.buscar_miniserie_por_data(chernobyl_miniserie.contenido_data)

      expect(encontrada).to be_a(Miniserie)
      expect(encontrada.id).to eq chernobyl_miniserie.id
      expect(repositorio.buscar_miniserie_por_data(otros_datos)).to be_nil
    end
  end

  describe 'existe_pelicula?' do
    it 'devuelve true si la película ya existe en el repositorio' do
      repositorio.save(matrix)
      expect(repositorio.existe_pelicula?(matrix.contenido_data)).to be true
    end

    it 'devuelve false si la película no existe en el repositorio' do
      contenido_data = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix',
                                         generos: ['Acción', 'Ciencia ficción'], anio: 1999,
                                         directores: ['Lana Wachowski', 'Lilly Wachowski'])
      expect(repositorio.existe_pelicula?(contenido_data)).to be false
    end

    it 'devuelve false si algun campo no coincide con el de la película guardada' do
      repositorio.save(matrix)
      contenido_data = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix',
                                         generos: ['Acción'], anio: 2002,
                                         directores: ['Lana Wachowski', 'Lilly Wachowski'])
      expect(repositorio.existe_pelicula?(contenido_data)).to be false
    end
  end

  describe 'existe_miniserie?' do
    it 'devuelve true si la miniserie ya existe en el repositorio' do
      repositorio.save(chernobyl_miniserie)
      expect(repositorio.existe_miniserie?(chernobyl_miniserie.contenido_data)).to be true
    end

    it 'devuelve false si la miniserie no existe en el repositorio' do
      contenido_data = ContenidoData.new(imdb_id: 'tt1234567', titulo: 'Chernobyl',
                                         generos: ['Drama'], anio: 2019,
                                         directores: ['Johan Renck'])
      expect(repositorio.existe_miniserie?(contenido_data)).to be false
    end

    it 'devuelve false si algun campo no coincide con el de la miniserie guardada' do
      repositorio.save(chernobyl_miniserie)
      contenido_data = ContenidoData.new(imdb_id: 'tt1234567', titulo: 'Chernobyl',
                                         generos: ['Drama'], anio: 2020,
                                         directores: ['Johan Renck'])
      expect(repositorio.existe_miniserie?(contenido_data)).to be false
    end
  end

  describe 'contenidos_cargados_desde' do
    it 'devuelve los contenidos cargados desde la fecha indicada, inclusive' do
      repositorio.save(matrix)
      repositorio.save(chernobyl_miniserie)

      contenidos = repositorio.contenidos_cargados_desde(Date.new(2026, 11, 10))

      expect(contenidos.map(&:titulo)).to eq ['Chernobyl']
    end

    it 'devuelve los contenidos del más reciente al más antiguo' do
      repositorio.save(matrix)
      repositorio.save(chernobyl_miniserie)

      contenidos = repositorio.contenidos_cargados_desde(Date.new(2026, 11, 5))

      expect(contenidos.map(&:titulo)).to eq %w[Chernobyl Matrix]
    end
  end

  describe 'buscar_miniserie_por_imdb_id' do
    it 'busca solo miniseries por imdb id y devuelve todas las coincidencias' do
      otros_datos = ContenidoData.new(
        imdb_id: chernobyl_miniserie.imdb_id,
        titulo: 'Otra miniserie',
        generos: ['Drama'],
        anio: 2019,
        directores: ['Johan Renck']
      )
      otra_miniserie = Miniserie.new(
        contenido_data: otros_datos,
        fecha_alta: Date.new(2026, 11, 10)
      )
      pelicula = Pelicula.new(
        contenido_data: chernobyl_miniserie.contenido_data,
        fecha_alta: Date.new(2026, 11, 10)
      )

      repositorio.save(chernobyl_miniserie)
      repositorio.save(otra_miniserie)
      repositorio.save(pelicula)

      encontradas = repositorio.buscar_miniseries_por_imdb_id(chernobyl_miniserie.imdb_id)

      expect(encontradas.map(&:id))
        .to contain_exactly(chernobyl_miniserie.id, otra_miniserie.id)
      expect(repositorio.buscar_miniseries_por_imdb_id('tt0000000')).to be_empty
    end
  end

  describe 'buscar_series_por_imdb_id' do
    it 'busca series por imdb id' do
      datos = ContenidoData.new(
        imdb_id: 'tt5753856', titulo: 'Dark', generos: ['Ciencia ficción'],
        anio: 2017, directores: ['Baran bo Odar']
      )
      fecha = Date.new(2026, 11, 10)
      serie = Serie.new(contenido_data: datos, fecha_alta: fecha)
      miniserie = Miniserie.new(contenido_data: datos, fecha_alta: fecha)
      repositorio.save(serie)
      repositorio.save(miniserie)

      expect(repositorio.buscar_series_por_imdb_id('tt5753856').map(&:id))
        .to eq [serie.id]
      expect(repositorio.buscar_series_por_imdb_id('tt0000000')).to be_empty
    end
  end

  it 'busca un contenido por su imdb id' do
    repositorio.save(matrix)

    expect(repositorio.buscar_por_imdb_id('tt0133093').titulo).to eq 'Matrix'
  end

  it 'no encuentra contenido si el imdb id no está cargado' do
    expect(repositorio.buscar_por_imdb_id('tt9999999')).to be_nil
  end

  it 'busca un capítulo por su imdb id' do
    repositorio.save(chernobyl_miniserie)
    capitulo_data = CapituloData.new(imdb_id: 'tt8162428', titulo: '1:23:45',
                                     anio: 2019, directores: ['Johan Renck'])
    capitulo = Capitulo.new(capitulo_data:, numero: 1, fecha_alta: Date.new(2026, 11, 10))
    repositorio.guardar_capitulo(chernobyl_miniserie, capitulo)

    expect(repositorio.buscar_por_imdb_id('tt8162428').titulo).to eq '1:23:45'
  end

  describe 'buscar_miniserie_de_un_capitulo' do
    it 'busca la miniserie a la que pertenece un capítulo' do
      repositorio.save(chernobyl_miniserie)
      datos = CapituloData.new(imdb_id: 'tt8162428', titulo: '1:23:45',
                               anio: 2019, directores: ['Johan Renck'])
      capitulo = Capitulo.new(capitulo_data: datos, numero: 1, fecha_alta: Date.new(2026, 11, 10))
      repositorio.guardar_capitulo(chernobyl_miniserie, capitulo)

      encontrada = repositorio.buscar_miniserie_de_un_capitulo(capitulo.imdb_id)
      expect(encontrada).to be_a(Miniserie)
      expect(encontrada.id).to eq(chernobyl_miniserie.id)
      expect(encontrada.capitulos.map(&:imdb_id)).to eq [capitulo.imdb_id]
    end
  end

  describe 'buscar_serie_de_un_capitulo' do
    it 'recupera la serie con sus capitulos a partir del imdb id de un capítulo' do
      datos = ContenidoData.new(
        imdb_id: 'tt5753856', titulo: 'Dark', generos: ['Ciencia ficción'],
        anio: 2017, directores: ['Baran bo Odar']
      )
      serie = Serie.new(contenido_data: datos, fecha_alta: Date.new(2026, 11, 10))
      repositorio.save(serie)

      capitulo_data = CapituloData.new(imdb_id: 'tt8162428', titulo: '1:23:45',
                                       anio: 2019, directores: ['Johan Renck'])
      capitulo = Capitulo.new(capitulo_data:, numero: 1, fecha_alta: Date.new(2026, 11, 10),
                              temporada: 1)
      repositorio.guardar_capitulo(serie, capitulo)

      encontrada = repositorio.buscar_serie_de_un_capitulo(capitulo.imdb_id)
      expect(encontrada).to be_a(Serie)
      expect(encontrada.id).to eq(serie.id)
      expect(encontrada.capitulos.map(&:imdb_id)).to eq [capitulo.imdb_id]
    end
  end

  it 'devuelve los contenidos de un género' do
    repositorio.save(matrix)
    repositorio.save(chernobyl_miniserie)

    expect(repositorio.del_genero('Acción').map(&:titulo)).to eq ['Matrix']
  end

  it 'sabe si un imdb id ya está registrado' do
    repositorio.save(matrix)

    expect(repositorio.existe_imdb_id?('tt0133093')).to be true
    expect(repositorio.existe_imdb_id?('tt9999999')).to be false
  end

  it 'busca los contenidos con el título pedido' do
    repositorio.save(matrix)
    repositorio.save(chernobyl_miniserie)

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
