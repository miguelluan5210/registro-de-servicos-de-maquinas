let
    // vai do primeiro lançamento (ou 31 dias atrás) até o dia operacional de hoje
    Hoje = Config{0}[Hoje],
    Datas0 = List.RemoveNulls(Servicos[DataOperacional]),
    Primeiro = List.Min(List.Combine({Datas0, {Date.AddDays(Hoje, -30)}})),
    Datas = List.Dates(Primeiro, Duration.Days(Hoje - Primeiro) + 1, #duration(1, 0, 0, 0)),
    Base = #table(type table [Data = date], List.Transform(Datas, each {_})),
    Ano = Table.AddColumn(Base, "Ano", each Date.Year([Data]), Int64.Type),
    MesNum = Table.AddColumn(Ano, "MesNum", each Date.Month([Data]), Int64.Type),
    AnoMes = Table.AddColumn(MesNum, "AnoMes", each [Ano] * 100 + [MesNum], Int64.Type),
    MesAno = Table.AddColumn(AnoMes, "MesAno", each Text.Lower(Text.Start(Date.MonthName([Data], "pt-BR"), 3)) & "/" & Text.End(Text.From([Ano]), 2), type text),
    InicioSemana = Table.AddColumn(MesAno, "InicioSemana", each Date.StartOfWeek([Data], Day.Monday), type date),
    Semana = Table.AddColumn(InicioSemana, "Semana", each "sem. " & Date.ToText([InicioSemana], "dd/MM/yy"), type text),
    DiaMes = Table.AddColumn(Semana, "DiaMes", each Date.ToText([Data], "dd/MM/yy"), type text),
    DiaSemana = Table.AddColumn(DiaMes, "DiaSemana", each Text.Proper(Text.Start(Date.DayOfWeekName([Data], "pt-BR"), 3)), type text),
    Offset = Table.AddColumn(DiaSemana, "OffsetDias", each Duration.Days([Data] - Hoje), Int64.Type),
    EHoje = Table.AddColumn(Offset, "EhHoje", each [OffsetDias] = 0, type logical)
in
    EHoje
