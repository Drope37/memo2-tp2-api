# rubocop:disable all
ENV['LOG_LEVEL'] ||= 'error'
ENV['APP_MODE'] = 'test'
require 'rack/test'
require 'rspec/expectations'
ENV['FECHA_AJUSTABLE'] = 'true'
require_relative '../../app.rb'
require 'faraday'

DB = Configuration.db
Sequel.extension :migration
logger = Configuration.logger
db = Configuration.db
db.loggers << logger
Sequel::Migrator.run(db, 'db/migrations')


include Rack::Test::Methods
def app
  Sinatra::Application
end


After do |_scenario|
  Faraday.post('/reset')
  RepositorioVisualizaciones.new.delete_all
  RepositorioContenidos.new.delete_all
  RepositorioCalificacionesPendientes.new.delete_all
  RepositorioCalificaciones.new.delete_all
  RepositorioUsuarios.new.delete_all
  proveedor_de_fecha = ProveedorDeFechaReal.new
  Sinatra::Application.set :proveedor_de_fecha_base, proveedor_de_fecha
  Sinatra::Application.set :proveedor_de_fecha, proveedor_de_fecha
end
