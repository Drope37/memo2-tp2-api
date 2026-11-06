Sequel.migration do
  up do
    create_table(:contenidos) do
      primary_key :id
      String :tipo, null: false
      String :imdb_id, null: false
      String :titulo, null: false
      column :generos, 'text[]', null: false
      Integer :anio, null: false
      column :directores, 'text[]', null: false
      Date :fecha_alta, null: false
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:contenidos)
  end
end
