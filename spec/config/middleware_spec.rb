require 'spec_helper'
require 'uuid'
require 'semantic_logger'
require_relative '../../config/middleware'

describe LogMiddleware do
  let(:app) { ->(_env) { [200, {}, [Thread.current[:cid]]] } }
  let(:pedido) { { 'REQUEST_METHOD' => 'GET', 'PATH_INFO' => '/version' } }

  it 'usa el correlation id que llega en la cabecera cid' do
    _, _, body = described_class.new(app).call(pedido.merge('HTTP_CID' => 'cid:prueba-1'))

    expect(body).to eq ['cid:prueba-1']
  end

  it 'genera un correlation id si no llega ninguno' do
    _, _, body = described_class.new(app).call(pedido)

    expect(body.first).to start_with('cid:')
  end

  it 'limpia el correlation id del thread al terminar el pedido' do
    described_class.new(app).call(pedido.merge('HTTP_CID' => 'cid:prueba-1'))

    expect(Thread.current[:cid]).to be_nil
  end

  it 'no loguea los pedidos a /version' do
    logger = instance_double(SemanticLogger::Logger, info: nil)

    described_class.new(app, logger:).call(pedido)

    expect(logger).not_to have_received(:info)
  end

  it 'no loguea los pedidos a /health' do
    logger = instance_double(SemanticLogger::Logger, info: nil)

    described_class.new(app, logger:).call(pedido.merge('PATH_INFO' => '/health'))

    expect(logger).not_to have_received(:info)
  end

  it 'loguea el pedido y la respuesta del resto de las rutas' do
    logger = instance_double(SemanticLogger::Logger, info: nil)

    described_class.new(app, logger:).call(pedido.merge('PATH_INFO' => '/contenidos'))

    expect(logger).to have_received(:info).twice
  end
end
