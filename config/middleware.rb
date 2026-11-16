class LogMiddleware
  def initialize(app, logger: SemanticLogger['restapi'])
    @app = app
    @logger = logger
  end

  def call(env)
    correlation_id = env['HTTP_CID'] || "cid:#{UUID.new.generate}"
    Thread.current[:cid] = correlation_id
    SemanticLogger.tagged(correlation_id) do
      pedido = "#{env['REQUEST_METHOD']} #{env['PATH_INFO']}"
      @logger.info("Recibido #{pedido}")
      status, headers, body = @app.call(env)
      @logger.info("Respondido #{pedido}: HTTP #{status}")
      [status, headers, body]
    end
  ensure
    Thread.current[:cid] = nil
  end
end
