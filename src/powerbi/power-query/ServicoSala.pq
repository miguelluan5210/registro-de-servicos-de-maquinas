let
    // uma linha por sala atendida em cada serviço (as salas são colunas Sim/Não na lstServicos)
    Base = Table.SelectColumns(Servicos, {"IdServico", "DataOperacional", "Maquina", "Ativo", "Sala_2", "Sala_3", "Sala_4", "Sala_5A", "Sala_5B", "Sala_6", "Sala_7"}),
    Linhas = Table.UnpivotOtherColumns(Base, {"IdServico", "DataOperacional", "Maquina", "Ativo"}, "Coluna", "Marcada"),
    SoMarcadas = Table.SelectRows(Linhas, each [Marcada] = true),
    Sala = Table.AddColumn(SoMarcadas, "Sala", each Text.AfterDelimiter([Coluna], "Sala_"), type text),
    Chave = Table.AddColumn(Sala, "ChaveServicoSala", each Text.From([IdServico]) & "|" & [Sala], type text),
    Final = Table.SelectColumns(Chave, {"ChaveServicoSala", "IdServico", "DataOperacional", "Maquina", "Sala", "Ativo"}),
    Tipos = Table.TransformColumnTypes(Final, {{"IdServico", Int64.Type}, {"DataOperacional", type date}, {"Maquina", type text}, {"Ativo", type logical}})
in
    Tipos
