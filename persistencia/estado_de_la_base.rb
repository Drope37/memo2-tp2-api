require 'sequel'

class EstadoDeLaBase
  def initialize(db = DB)
    @db = db
  end

  def disponible?
    @db.fetch('SELECT 1').single_value == 1
  rescue Sequel::DatabaseError
    false
  end
end
