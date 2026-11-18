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
end
