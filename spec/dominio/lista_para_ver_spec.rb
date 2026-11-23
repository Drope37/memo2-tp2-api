require 'spec_helper'
require 'date'
require_relative '../../dominio/lista_para_ver'
require_relative '../../dominio/repositorios'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/serie'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/usuario'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../persistencia/repositorio_contenidos_en_lista'

describe ListaParaVer do
  let(:juan) { Usuario.new(telegram_id: 1001, email: 'juan@mail.com', id: 7) }
  let(:matrix) do
    datos = ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                              anio: 1999, directores: ['Wachowski'])
    Pelicula.new(contenido_data: datos, fecha_alta: Date.new(2026, 11, 5))
  end
  let(:repositorio_usuarios) { instance_double(RepositorioUsuarios, buscar_por_telegram_id: juan) }
  let(:repositorio_contenidos) do
    instance_double(RepositorioContenidos, buscar_por_imdb_id: matrix)
  end
  let(:repositorio_contenidos_en_lista) do
    instance_double(RepositorioContenidosEnLista, save: nil, en_lista?: false)
  end
  let(:dark) do
    datos = ContenidoData.new(imdb_id: 'tt5753856', titulo: 'Dark', generos: ['Ciencia ficción'],
                              anio: 2017, directores: ['Baran bo Odar'])
    Serie.new(contenido_data: datos, fecha_alta: Date.new(2026, 11, 5))
  end
  let(:repositorios) do
    instance_double(Repositorios, usuarios: repositorio_usuarios,
                                  contenidos: repositorio_contenidos,
                                  contenidos_en_lista: repositorio_contenidos_en_lista)
  end
  let(:lista) { described_class.new(repositorios) }

  it 'agrega a la lista del usuario el contenido elegido' do
    lista.agregar(telegram_id: 1001, imdb_ids: ['tt0133093'])

    expect(repositorio_contenidos_en_lista)
      .to have_received(:save).with(have_attributes(usuario: juan, contenido: matrix))
  end

  it 'devuelve los contenidos de la lista del usuario' do
    allow(repositorio_contenidos_en_lista).to receive(:contenidos_de).with(usuario_id: 7)
                                                                     .and_return([matrix])

    expect(lista.contenidos(telegram_id: 1001)).to eq [matrix]
  end

  it 'rechaza agregar un contenido que ya está en la lista del usuario' do
    allow(repositorio_contenidos_en_lista).to receive(:en_lista?)
      .with(usuario_id: 7, imdb_id: 'tt0133093').and_return(true)

    expect { lista.agregar(telegram_id: 1001, imdb_ids: ['tt0133093']) }
      .to raise_error(ContenidoYaEnListaError)
    expect(repositorio_contenidos_en_lista).not_to have_received(:save)
  end

  it 'agrega a la lista del usuario el contenido con el título pedido' do
    allow(repositorio_contenidos).to receive(:buscar_por_titulo).with('Dark').and_return([dark])
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id).with('tt5753856').and_return(dark)

    lista.agregar_por_titulo(telegram_id: 1001, titulo: 'Dark')

    expect(repositorio_contenidos_en_lista)
      .to have_received(:save).with(have_attributes(usuario: juan, contenido: dark))
  end
end
