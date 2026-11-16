Sequel.migration do
  up do
    create_table(:calificaciones) do
      primary_key :id
      foreign_key :usuario_id, :usuarios, null: false, on_delete: :cascade
      String :imdb_id, null: false
      Integer :puntaje, null: false
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:calificaciones)
  end
end
