require 'spec_helper'
require 'webmock/rspec'
require_relative '../../dominio/informacion_de_contenido'
require_relative '../../adaptadores/proveedor_de_informacion_omdb'

describe ProveedorDeInformacionOmdb do
  let(:proveedor) { described_class.new(url: 'https://omdb.test/', api_key: 'clave') }

  it 'traduce la respuesta de OMDb a la información del contenido' do
    respuesta = { Title: 'The Matrix', Year: '1999', Director: 'Lana Wachowski, Lilly Wachowski',
                  Actors: 'Keanu Reeves, Laurence Fishburne', Plot: 'A computer hacker learns the truth.',
                  imdbRating: '8.7', Response: 'True' }
    stub_request(:get, 'https://omdb.test/').with(query: { i: 'tt0133093', apikey: 'clave' })
                                            .to_return(status: 200, body: respuesta.to_json)

    expect(proveedor.informacion_de('tt0133093')).to eq InformacionDeContenido.new(
      titulo: 'The Matrix', anio: '1999', director: 'Lana Wachowski, Lilly Wachowski',
      actores: 'Keanu Reeves, Laurence Fishburne', sinopsis: 'A computer hacker learns the truth.',
      puntaje_imdb: '8.7'
    )
  end

  it 'loguea el imdb id y el código de respuesta, sin la API key' do
    logger = instance_double('SemanticLogger::Logger')
    stub_request(:get, 'https://omdb.test/').with(query: { i: 'tt0133093', apikey: 'clave' })
                                            .to_return(status: 200, body: '{}')

    expect(logger).to receive(:info).with('OMDb tt0133093: HTTP 200')

    proveedor_con_log = described_class.new(url: 'https://omdb.test/', api_key: 'clave', logger:)
    proveedor_con_log.informacion_de('tt0133093')
  end

  it 'lee la URL del póster que tiene OMDb' do
    respuesta = { Title: 'The Matrix', Poster: 'https://posters.test/matrix.jpg', Response: 'True' }
    stub_request(:get, 'https://omdb.test/').with(query: { i: 'tt0133093', apikey: 'clave' })
                                            .to_return(status: 200, body: respuesta.to_json)

    expect(proveedor.informacion_de('tt0133093').poster).to eq 'https://posters.test/matrix.jpg'
  end

  it 'no informa un póster cuando OMDb responde N/A' do
    respuesta = { Title: 'The Matrix', Poster: 'N/A', Response: 'True' }
    stub_request(:get, 'https://omdb.test/').with(query: { i: 'tt0133093', apikey: 'clave' })
                                            .to_return(status: 200, body: respuesta.to_json)

    expect(proveedor.informacion_de('tt0133093').poster).to be_nil
  end

  it 'avisa que no hay información cuando OMDb no tiene el contenido' do
    respuesta = { Response: 'False', Error: 'Error getting data.' }
    stub_request(:get, 'https://omdb.test/').with(query: { i: 'tt0000000', apikey: 'clave' })
                                            .to_return(status: 200, body: respuesta.to_json)

    expect { proveedor.informacion_de('tt0000000') }.to raise_error(InformacionNoEncontradaError)
  end

  it 'avisa que el servicio externo no está disponible si OMDb rechaza la API key' do
    respuesta = { Response: 'False', Error: 'Invalid API key!' }
    stub_request(:get, 'https://omdb.test/').with(query: { i: 'tt0133093', apikey: 'clave' })
                                            .to_return(status: 401, body: respuesta.to_json)

    expect { proveedor.informacion_de('tt0133093') }
      .to raise_error(ServicioExternoNoDisponibleError)
  end

  it 'avisa que el servicio externo no está disponible si OMDb falla' do
    pagina_de_error = '<html>Service Unavailable</html>'
    stub_request(:get, 'https://omdb.test/').with(query: { i: 'tt0133093', apikey: 'clave' })
                                            .to_return(status: 503, body: pagina_de_error)

    expect { proveedor.informacion_de('tt0133093') }
      .to raise_error(ServicioExternoNoDisponibleError)
  end

  it 'avisa que el servicio externo no está disponible si OMDb no contesta a tiempo' do
    stub_request(:get, 'https://omdb.test/').with(query: { i: 'tt0133093', apikey: 'clave' })
                                            .to_timeout

    expect { proveedor.informacion_de('tt0133093') }
      .to raise_error(ServicioExternoNoDisponibleError)
  end

  it 'avisa que el servicio externo no está disponible si no se puede conectar con OMDb' do
    stub_request(:get, 'https://omdb.test/').with(query: { i: 'tt0133093', apikey: 'clave' })
                                            .to_raise(Errno::ECONNREFUSED)

    expect { proveedor.informacion_de('tt0133093') }
      .to raise_error(ServicioExternoNoDisponibleError)
  end

  it 'avisa que el servicio externo no está disponible si no encuentra el servidor de OMDb' do
    stub_request(:get, 'https://omdb.test/').with(query: { i: 'tt0133093', apikey: 'clave' })
                                            .to_raise(SocketError)

    expect { proveedor.informacion_de('tt0133093') }
      .to raise_error(ServicioExternoNoDisponibleError)
  end

  it 'avisa que el servicio externo no está disponible si se corta la conexión con OMDb' do
    stub_request(:get, 'https://omdb.test/').with(query: { i: 'tt0133093', apikey: 'clave' })
                                            .to_raise(Errno::ECONNRESET)

    expect { proveedor.informacion_de('tt0133093') }
      .to raise_error(ServicioExternoNoDisponibleError)
  end
end
