let
    Cad = Cadastros,
    Sal = Table.SelectRows(Cad, each [Tipo] = "Sala" and [Codigo] <> null and [Codigo] <> ""),
    Final = Table.RenameColumns(Table.SelectColumns(Sal, {"Codigo", "Ordem", "Ativo"}), {{"Codigo", "Sala"}, {"Ativo", "Ativa"}}),
    Rotulo = Table.AddColumn(Final, "SalaRotulo", each "Sala " & [Sala], type text),
    Tipos = Table.TransformColumnTypes(Rotulo, {{"Sala", type text}, {"Ordem", type number}, {"Ativa", type logical}})
in
    Tipos
