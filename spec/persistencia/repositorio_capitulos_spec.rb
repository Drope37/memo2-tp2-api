require 'integration_helper'
require 'date'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/capitulo_data'
require_relative '../../dominio/capitulo'
require_relative '../../dominio/serie'
require_relative '../../dominio/miniserie'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../persistencia/repositorio_capitulos'

describe 'RepositorioCapitulos', :integration do
  let(:repositorio_capitulos) { RepositorioCapitulos.new }
  let(:repositorio_contenidos) { RepositorioContenidos.new }
  let(:fecha) { Date.new(2026, 11, 10) }

  it 'trae en una consulta los capítulos de varios contenidos, agrupados y en orden' do
    dark = guardar(Serie, 'tt5753856', 'Dark')
    chernobyl = guardar(Miniserie, 'tt7366338', 'Chernobyl')
    guardar(Miniserie, 'tt0185906', 'Band of Brothers')
    guardar_capitulo(dark, 'tt9931302', numero: 1, temporada: 2)
    guardar_capitulo(dark, 'tt9931102', numero: 2, temporada: 1)
    guardar_capitulo(dark, 'tt9931101', numero: 1, temporada: 1)
    guardar_capitulo(chernobyl, 'tt8162428', numero: 1)

    capitulos = repositorio_capitulos.de_contenidos([dark.id, chernobyl.id])

    expect(capitulos.transform_values { |de_un_contenido| de_un_contenido.map(&:imdb_id) })
      .to eq(dark.id => %w[tt9931101 tt9931102 tt9931302], chernobyl.id => ['tt8162428'])
  end

  def guardar(tipo, imdb_id, titulo)
    data = ContenidoData.new(imdb_id:, titulo:, generos: ['Drama'], anio: 2019,
                             directores: ['Johan Renck'])
    repositorio_contenidos.save(tipo.new(contenido_data: data, fecha_alta: fecha))
  end

  def guardar_capitulo(contenido, imdb_id, numero:, temporada: 1)
    data = CapituloData.new(imdb_id:, titulo: "Capítulo #{numero}", anio: 2019,
                            directores: ['Johan Renck'])
    capitulo = Capitulo.new(capitulo_data: data, numero:, temporada:, fecha_alta: fecha)
    repositorio_contenidos.guardar_capitulo(contenido, capitulo)
  end

  it 'actualiza el título sin cambiar el id ni las fechas de un capítulo de miniserie' do
    miniserie = guardar(Miniserie, 'tt1234567', 'Chernobyl')
    original = guardar_capitulo(miniserie, 'tt8162428', numero: 1)
    fila_antes = DB[:capitulos].first(id: original.id)
    datos = CapituloData.new(
      imdb_id: original.imdb_id, titulo: '1:23:45 corregido',
      anio: original.anio, directores: original.directores
    )
    editado = Capitulo.new(capitulo_data: datos, numero: original.numero,
                           temporada: original.temporada, fecha_alta: original.fecha_alta,
                           id: original.id)
    repositorio_capitulos.actualizar(miniserie, editado)

    recuperado = repositorio_capitulos.buscar_por_imdb_id(original.imdb_id)
    expect(recuperado).to have_attributes(
      id: original.id, imdb_id: original.imdb_id, numero: original.numero,
      titulo: '1:23:45 corregido', temporada: original.temporada,
      anio: original.anio, directores: original.directores, fecha_alta: original.fecha_alta
    )
    campos_fijos = %i[id imdb_id numero temporada anio directores fecha_alta]
    expect(DB[:capitulos].first(id: original.id).slice(*campos_fijos))
      .to eq(fila_antes.slice(*campos_fijos))
  end
end
