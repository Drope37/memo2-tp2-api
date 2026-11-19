class LogMiddleware
  RUTAS_SIN_LOG = ['/version', '/health'].freeze

  def initialize(app, logger: SemanticLogger['restapi'])
    @app = app
    @logger = logger
  end

  def call(env)
    correlation_id = env['HTTP_CID'] || "cid:#{UUID.new.generate}"
    Thread.current[:cid] = correlation_id
    SemanticLogger.tagged(correlation_id) { procesar(env) }
  ensure
    Thread.current[:cid] = nil
  end

  private

  def procesar(env)
    return @app.call(env) if RUTAS_SIN_LOG.include?(env['PATH_INFO'])

    pedido = "#{env['REQUEST_METHOD']} #{env['PATH_INFO']}"
    @logger.info("Recibido #{pedido}")
    status, headers, body = @app.call(env)
    @logger.info("Respondido #{pedido}: HTTP #{status}")
    [status, headers, body]
  end
end
