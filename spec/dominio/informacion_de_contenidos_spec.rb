require 'spec_helper'
require 'date'
require_relative '../../dominio/informacion_de_contenidos'
require_relative '../../dominio/repositorios'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/contenido_data'
require_relative '../../dominio/usuario'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../persistencia/repositorio_usuarios'
require_relative '../../adaptadores/proveedor_de_informacion_omdb'

describe InformacionDeContenidos do
  let(:usuario) { Usuario.new(telegram_id: 1001, email: 'juan@mail.com') }
  let(:datos) do
    ContenidoData.new(imdb_id: 'tt0133093', titulo: 'Matrix', generos: ['Acción'],
                      anio: 1999, directores: ['Wachowski'])
  end
  let(:pelicula) { Pelicula.new(contenido_data: datos, fecha_alta: Date.new(2026, 11, 5)) }
  let(:psicosis) do
    datos = ContenidoData.new(imdb_id: 'tt0054215', titulo: 'Psicosis', generos: ['Drama'],
                              anio: 1960, directores: ['Alfred Hitchcock'])
    Pelicula.new(contenido_data: datos, fecha_alta: Date.new(2026, 11, 5))
  end
  let(:remake) do
    datos = ContenidoData.new(imdb_id: 'tt0155975', titulo: 'Psicosis', generos: ['Drama'],
                              anio: 1998, directores: ['Gus Van Sant'])
    Pelicula.new(contenido_data: datos, fecha_alta: Date.new(2026, 11, 5))
  end
  let(:repositorio_usuarios) do
    instance_double(RepositorioUsuarios, buscar_por_telegram_id: usuario)
  end
  let(:repositorio_contenidos) do
    instance_double(RepositorioContenidos, buscar_por_titulo: [pelicula],
                                           buscar_por_imdb_id: psicosis)
  end
  let(:repositorios) do
    instance_double(Repositorios, usuarios: repositorio_usuarios,
                                  contenidos: repositorio_contenidos)
  end
  let(:proveedor_de_informacion) do
    instance_double(ProveedorDeInformacionOmdb, informacion_de: :informacion_de_matrix)
  end
  let(:informacion) { described_class.new(repositorios, proveedor_de_informacion) }

  it 'pide al proveedor la información del contenido encontrado por título' do
    expect(informacion.de_titulo('Matrix', telegram_id: 1001)).to eq :informacion_de_matrix
    expect(repositorio_contenidos).to have_received(:buscar_por_titulo).with('Matrix')
    expect(proveedor_de_informacion).to have_received(:informacion_de).with('tt0133093')
  end

  it 'rechaza el pedido si no hay un contenido con ese título' do
    allow(repositorio_contenidos).to receive(:buscar_por_titulo).with('Gladiator').and_return([])

    expect { informacion.de_titulo('Gladiator', telegram_id: 1001) }
      .to raise_error(ContenidoInexistenteError)
    expect(proveedor_de_informacion).not_to have_received(:informacion_de)
  end

  it 'rechaza el pedido de una cuenta de Telegram no registrada' do
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(3003).and_return(nil)

    expect { informacion.de_titulo('Matrix', telegram_id: 3003) }
      .to raise_error(CuentaNoRegistradaError)
    expect(repositorio_contenidos).not_to have_received(:buscar_por_titulo)
    expect(proveedor_de_informacion).not_to have_received(:informacion_de)
  end

  it 'avisa que no hay información si el proveedor no la tiene' do
    allow(proveedor_de_informacion).to receive(:informacion_de)
      .and_raise(InformacionNoEncontradaError)

    expect { informacion.de_titulo('Matrix', telegram_id: 1001) }
      .to raise_error(InformacionNoEncontradaError, 'No hay información del contenido')
  end

  it 'ofrece elegir entre los contenidos que tienen el título pedido' do
    allow(repositorio_contenidos).to receive(:buscar_por_titulo).with('Psicosis')
                                                                .and_return([psicosis, remake])

    expect(informacion.de_titulo('Psicosis', telegram_id: 1001))
      .to eq OpcionesDeContenido.new(contenidos: [psicosis, remake])
    expect(proveedor_de_informacion).not_to have_received(:informacion_de)
  end

  it 'pide al proveedor la información del contenido elegido' do
    expect(informacion.de_imdb_id('tt0054215', telegram_id: 1001)).to eq :informacion_de_matrix
    expect(proveedor_de_informacion).to have_received(:informacion_de).with('tt0054215')
  end

  it 'rechaza el pedido del contenido elegido de una cuenta de Telegram no registrada' do
    allow(repositorio_usuarios).to receive(:buscar_por_telegram_id).with(3003).and_return(nil)

    expect { informacion.de_imdb_id('tt0054215', telegram_id: 3003) }
      .to raise_error(CuentaNoRegistradaError)
    expect(proveedor_de_informacion).not_to have_received(:informacion_de)
  end

  it 'rechaza el pedido de un contenido elegido que no está en el catálogo' do
    allow(repositorio_contenidos).to receive(:buscar_por_imdb_id).with('tt0000000').and_return(nil)

    expect { informacion.de_imdb_id('tt0000000', telegram_id: 1001) }
      .to raise_error(ContenidoInexistenteError)
    expect(proveedor_de_informacion).not_to have_received(:informacion_de)
  end
end
