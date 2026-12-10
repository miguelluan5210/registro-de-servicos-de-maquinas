let
    Cad = Cadastros,
    Maq = Table.SelectRows(Cad, each [Tipo] = "Máquina" and [Codigo] <> null and [Codigo] <> ""),
    Final = Table.RenameColumns(Table.SelectColumns(Maq, {"Codigo", "Ordem", "Ativo"}), {{"Codigo", "Maquina"}, {"Ativo", "Ativa"}}),
    Rotulo = Table.AddColumn(Final, "Situacao", each if [Ativa] then "Ativa" else "Desativada", type text),
    // máquina que aparece em lançamento mas não está no cadastro entra como desativada (não some dos números)
    Usadas = List.Distinct(List.RemoveNulls(Servicos[Maquina])),
    Faltam = List.Difference(Usadas, Final[Maquina]),
    Extras = #table(type table [Maquina = text, Ordem = number, Ativa = logical, Situacao = text], List.Transform(Faltam, each {_, 999, false, "Fora do cadastro"})),
    Tudo = Table.Combine({Rotulo, Extras}),
    Tipos = Table.TransformColumnTypes(Tudo, {{"Maquina", type text}, {"Ordem", type number}, {"Ativa", type logical}})
in
    Tipos
