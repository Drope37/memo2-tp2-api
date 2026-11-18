Sequel.migration do
  up do
    create_table(:generos) do
      primary_key :id
      String :nombre, null: false, unique: true
      Boolean :habilitado, null: false, default: true
    end
  end

  down do
    drop_table(:generos)
  end
end
