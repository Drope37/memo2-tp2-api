require 'spec_helper'
require_relative '../../dominio/generos'
require_relative '../../persistencia/repositorio_generos'
require_relative '../../persistencia/repositorio_contenidos'

describe Generos do
  let(:repositorio_generos) do
    instance_double(RepositorioGeneros, habilitados: %w[Acción Drama], save: nil,
                                        existe_nombre?: false, deshabilitar: nil,
                                        volver_a_habilitar: nil, nombre_guardado: nil)
  end
  let(:repositorio_contenidos) { instance_double(RepositorioContenidos, del_genero: []) }
  let(:generos) { described_class.new(repositorio_generos, repositorio_contenidos) }

  it 'devuelve los géneros habilitados' do
    expect(generos.habilitados).to eq %w[Acción Drama]
  end

  it 'reconoce un género habilitado sin importar mayúsculas' do
    expect(generos.configurado('ACCIÓN')).to eq 'Acción'
  end

  it 'rechaza un género que no está habilitado' do
    expect { generos.configurado('Comedia') }.to raise_error(GeneroNoConfiguradoError)
  end

  it 'acepta una lista de géneros habilitados' do
    expect { generos.validar_habilitados(%w[Acción Drama]) }.not_to raise_error
  end

  it 'rechaza una lista con algún género que no está habilitado' do
    expect { generos.validar_habilitados(%w[Acción Comedia]) }
      .to raise_error(GeneroNoConfiguradoError)
  end

  it 'habilita un género nuevo' do
    expect(generos.habilitar('Comedia')).to eq 'Comedia'
    expect(repositorio_generos).to have_received(:save).with('Comedia')
  end

  it 'rechaza habilitar un género sin nombre' do
    [nil, '', '   '].each do |nombre|
      expect { generos.habilitar(nombre) }.to raise_error(NombreDeGeneroObligatorioError)
    end

    expect(repositorio_generos).not_to have_received(:save)
  end

  it 'rechaza habilitar un género ya registrado' do
    allow(repositorio_generos).to receive(:existe_nombre?).with('Drama').and_return(true)

    expect { generos.habilitar('Drama') }.to raise_error(GeneroYaRegistradoError)
    expect(repositorio_generos).not_to have_received(:save)
  end

  it 'deshabilita un género' do
    allow(repositorio_generos).to receive(:nombre_guardado).with('Comedia').and_return('Comedia')

    generos.deshabilitar('Comedia')

    expect(repositorio_generos).to have_received(:deshabilitar).with('Comedia')
  end

  it 'rechaza deshabilitar un género que no existe' do
    expect { generos.deshabilitar('Terror') }.to raise_error(GeneroInexistenteError)
    expect(repositorio_generos).not_to have_received(:deshabilitar)
  end

  it 'rechaza deshabilitar un género con contenidos' do
    allow(repositorio_generos).to receive(:nombre_guardado).with('Drama').and_return('Drama')
    allow(repositorio_contenidos).to receive(:del_genero).with('Drama').and_return([:matrix])

    expect { generos.deshabilitar('Drama') }.to raise_error(GeneroConContenidosError)
    expect(repositorio_generos).not_to have_received(:deshabilitar)
  end

  it 'vuelve a habilitar un género' do
    allow(repositorio_generos).to receive(:existe_nombre?).with('Comedia').and_return(true)

    generos.volver_a_habilitar('Comedia')

    expect(repositorio_generos).to have_received(:volver_a_habilitar).with('Comedia')
  end

  it 'rechaza volver a habilitar un género que no existe' do
    expect { generos.volver_a_habilitar('Terror') }.to raise_error(GeneroInexistenteError)
    expect(repositorio_generos).not_to have_received(:volver_a_habilitar)
  end

  it 'rechaza deshabilitar un género con contenidos aunque el nombre venga con otras mayúsculas' do
    allow(repositorio_generos).to receive(:nombre_guardado).with('drama').and_return('Drama')
    allow(repositorio_contenidos).to receive(:del_genero).with('Drama').and_return([:matrix])

    expect { generos.deshabilitar('drama') }.to raise_error(GeneroConContenidosError)
    expect(repositorio_generos).not_to have_received(:deshabilitar)
  end
end
