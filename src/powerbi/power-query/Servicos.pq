let
    Fonte = SharePoint.Tables("https://empresa.sharepoint.com/sites/processos", [Implementation = "2.0", ViewMode = "All"]),
    Navegação = Fonte{[Title = "lstServicos"]}[Items],
    // nome de cada coluna: usa o 1º que existir. Se uma coluna sumir (renomeada ou apagada no SharePoint),
    // a atualização para com erro em vez de mostrar número errado
    Mapa = {
        {"IdServico", {"ID"}},
        {"Chave", {"Title"}},
        {"DataOperacional", {"field_1", "DataOperacional"}},
        {"Maquina", {"field_2", "Maquina"}},
        {"Turno", {"field_3", "Turno"}},
        {"Inicio", {"field_4", "Inicio"}},
        {"Fim", {"field_5", "Fim"}},
        {"HorimetroInicial", {"field_6", "HorimetroInicial"}},
        {"HorimetroFinal", {"field_7", "HorimetroFinal"}},
        {"Sala_2", {"field_8", "Sala_2"}},
        {"Sala_3", {"field_9", "Sala_3"}},
        {"Sala_4", {"field_10", "Sala_4"}},
        {"Sala_5A", {"field_11", "Sala_5A"}},
        {"Sala_5B", {"field_12", "Sala_5B"}},
        {"Sala_6", {"field_13", "Sala_6"}},
        {"Sala_7", {"field_14", "Sala_7"}},
        {"Operador", {"field_15", "PilotoNome"}},
        {"OperadorEmail", {"field_16", "PilotoEmail"}},
        {"Avaliacao", {"field_17", "Avaliacao"}},
        {"Justificativa", {"field_18", "JustificativaAvaliacao"}},
        {"ResponsavelSala", {"field_19", "ResponsavelSalaNome"}},
        {"ResponsavelMatricula", {"field_20", "ResponsavelSalaMatricula"}},
        {"FaltaCaixa", {"field_21", "FaltaCaixa"}},
        {"FaltaCaixaInicio", {"field_22", "FaltaCaixaInicio"}},
        {"FaltaCaixaFim", {"field_23", "FaltaCaixaFim"}},
        {"Observacao", {"field_24", "Observacao"}},
        {"Situacao", {"field_25", "Situacao"}},
        {"MotivoCancelamento", {"field_26", "MotivoCancelamento"}},
        {"CriadoPor", {"field_27", "CriadoPorEmail"}}
    },
    // colunas novas: se ainda não foram criadas na lista, entram vazias
    Opcionais = {
        {"Basculamento", {"Basculamento", "Basculada", "VarredeiraBasculada"}}
    },
    Origem = List.Transform(Mapa, (c) =>
        let
            Achados = List.Select(c{1}, each Table.HasColumns(Navegação, _))
        in
            if List.IsEmpty(Achados)
            then error Error.Record("Coluna não encontrada", "A lista lstServicos não tem a coluna " & c{0} & ". Confira se ela foi renomeada ou apagada no SharePoint.", c{0})
            else Achados{0}),
    OrigemOpc = List.Transform(Opcionais, (c) => List.First(List.Select(c{1}, each Table.HasColumns(Navegação, _)), null)),
    ParesOpc = List.Select(List.Zip({OrigemOpc, List.Transform(Opcionais, each _{0})}), each _{0} <> null),
    Colunas = Table.SelectColumns(Navegação, Origem & List.Transform(ParesOpc, each _{0})),
    Renomeado0 = Table.RenameColumns(Colunas, List.Select(List.Zip({Origem, List.Transform(Mapa, each _{0})}) & ParesOpc, each _{0} <> _{1})),
    Faltando = List.Select(List.Transform(Opcionais, each _{0}), each not Table.HasColumns(Renomeado0, _)),
    Renomeado = List.Accumulate(Faltando, Renomeado0, (t, n) => Table.AddColumn(t, n, each null)),
    // escolha pode vir como texto ou como registro {Value = ...}
    Txt = (v) => if v = null then null else if v is record then Text.Trim(Text.From(Record.FieldOrDefault(v, "Value", null))) else Text.Trim(Text.From(v)),
    Textos = Table.TransformColumns(Renomeado, {
        {"Maquina", Txt, type nullable text}, {"Turno", Txt, type nullable text}, {"Avaliacao", Txt, type nullable text},
        {"Situacao", Txt, type nullable text}, {"Operador", each if _ = null then null else Text.Proper(Text.Trim(_)), type nullable text},
        {"OperadorEmail", each if _ = null then null else Text.Lower(Text.Trim(_)), type nullable text},
        // serviço antigo (antes da pergunta existir) fica como "Não informado"
        {"Basculamento", each let b = Txt(_) in if b = null or b = "" then "Não informado" else b, type text}
    }),
    Tipos = Table.TransformColumnTypes(Textos, {
        {"IdServico", Int64.Type}, {"Chave", type text}, {"DataOperacional", type datetime}, {"Inicio", type datetime}, {"Fim", type datetime},
        {"HorimetroInicial", type number}, {"HorimetroFinal", type number},
        {"Sala_2", type logical}, {"Sala_3", type logical}, {"Sala_4", type logical}, {"Sala_5A", type logical}, {"Sala_5B", type logical}, {"Sala_6", type logical}, {"Sala_7", type logical},
        {"Justificativa", type text}, {"ResponsavelSala", type text}, {"ResponsavelMatricula", type text}, {"FaltaCaixa", type logical},
        {"FaltaCaixaInicio", type datetime}, {"FaltaCaixaFim", type datetime}, {"Observacao", type text}, {"MotivoCancelamento", type text},
        {"CriadoPor", type text}
    }),
    // o SharePoint devolve data/hora em UTC: passa pro horário de Brasília
    HoraLocal = Table.TransformColumns(Tipos, {
        {"DataOperacional", each if _ = null then null else DateTime.Date(_ + #duration(0, FusoHorario, 0, 0)), type nullable date},
        {"Inicio", each if _ = null then null else _ + #duration(0, FusoHorario, 0, 0), type nullable datetime},
        {"Fim", each if _ = null then null else _ + #duration(0, FusoHorario, 0, 0), type nullable datetime},
        {"FaltaCaixaInicio", each if _ = null then null else _ + #duration(0, FusoHorario, 0, 0), type nullable datetime},
        {"FaltaCaixaFim", each if _ = null then null else _ + #duration(0, FusoHorario, 0, 0), type nullable datetime}
    }),
    Ativo = Table.AddColumn(HoraLocal, "Ativo", each [Situacao] = "Ativo", type logical),
    HorasHor = Table.AddColumn(Ativo, "HorasHorimetro", each if [HorimetroInicial] = null or [HorimetroFinal] = null then null else [HorimetroFinal] - [HorimetroInicial], type nullable number),
    HorasRel = Table.AddColumn(HorasHor, "HorasRelogio", each if [Inicio] = null or [Fim] = null then null else Duration.TotalHours([Fim] - [Inicio]), type nullable number),
    Dif = Table.AddColumn(HorasRel, "DifHorimetroRelogio", each if [HorasHorimetro] = null or [HorasRelogio] = null then null else [HorasHorimetro] - [HorasRelogio], type nullable number),
    Salas = Table.AddColumn(Dif, "Salas", each Text.Combine(List.Select({if [Sala_2] = true then "2" else null, if [Sala_3] = true then "3" else null, if [Sala_4] = true then "4" else null, if [Sala_5A] = true then "5A" else null, if [Sala_5B] = true then "5B" else null, if [Sala_6] = true then "6" else null, if [Sala_7] = true then "7" else null}, each _ <> null), ", "), type text),
    QtdSalas = Table.AddColumn(Salas, "QtdSalas", each List.Count(List.Select({[Sala_2], [Sala_3], [Sala_4], [Sala_5A], [Sala_5B], [Sala_6], [Sala_7]}, each _ = true)), Int64.Type),
    Falta = Table.AddColumn(QtdSalas, "FaltaCaixaMin", each if [FaltaCaixa] = true and [FaltaCaixaInicio] <> null and [FaltaCaixaFim] <> null then Duration.TotalMinutes([FaltaCaixaFim] - [FaltaCaixaInicio]) else null, type nullable number),
    // lacuna de horímetro: horas entre o fim do serviço anterior da mesma máquina e o início deste (só ativos)
    Ativos = Table.SelectRows(Falta, each [Ativo] and [Maquina] <> null and [Inicio] <> null),
    PorMaquina = Table.Group(Ativos, {"Maquina"}, {{"Linhas", (t) =>
        let
            Ordenado = Table.Buffer(Table.Sort(t, {{"Inicio", Order.Ascending}})),
            Finais = List.Buffer(Ordenado[HorimetroFinal]),
            ComIndice = Table.AddIndexColumn(Ordenado, "Pos", 0, 1, Int64.Type)
        in
            Table.AddColumn(ComIndice, "LacunaHorimetro", each if [Pos] = 0 or [HorimetroInicial] = null or Finais{[Pos] - 1} = null then null else [HorimetroInicial] - Finais{[Pos] - 1}, type nullable number),
        type table}}),
    Lacunas = if Table.IsEmpty(PorMaquina) then #table(type table [IdServico = Int64.Type, LacunaHorimetro = number], {})
        else Table.SelectColumns(Table.Combine(PorMaquina[Linhas]), {"IdServico", "LacunaHorimetro"}),
    Junta = Table.NestedJoin(Falta, {"IdServico"}, Lacunas, {"IdServico"}, "L", JoinKind.LeftOuter),
    Final = Table.ExpandTableColumn(Junta, "L", {"LacunaHorimetro"}),
    Tipado = Table.TransformColumnTypes(Final, {{"LacunaHorimetro", type number}})
in
    Tipado
