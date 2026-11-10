Sequel.migration do
  up do
    create_table(:capitulos) do
      primary_key :id
      foreign_key :contenido_id, :contenidos, null: false, on_delete: :cascade
      String :imdb_id, null: false
      Integer :temporada, null: false
      Integer :numero, null: false
      String :titulo, null: false
      Integer :anio, null: false
      column :directores, 'text[]', null: false
      Date :fecha_alta, null: false
      Date :created_on
      Date :updated_on

      index %i[contenido_id temporada numero], unique: true
    end
  end

  down do
    drop_table(:capitulos)
  end
end
