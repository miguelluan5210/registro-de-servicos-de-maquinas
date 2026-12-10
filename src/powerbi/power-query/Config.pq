let
    Cad = Cadastros,
    Agora = DateTimeZone.RemoveZone(DateTimeZone.SwitchZone(DateTimeZone.UtcNow(), FusoHorario)),
    // parâmetros cadastrados no app (Cadastros > Parâmetros). Vazio ou inválido usa o valor da planilha antiga
    Valor = (codigo as text, padrao as number) as number =>
        let
            Linhas = Table.SelectRows(Cad, each [Tipo] = "Parâmetro" and [Codigo] = codigo),
            Texto = if Table.IsEmpty(Linhas) then null else Linhas{0}[Valor],
            Numero = try Number.FromText(Text.Replace(Texto, ",", "."), "en-US") otherwise null
        in
            if Numero = null or Numero < 0 then padrao else Numero,
    HoraTxt = let L = Table.SelectRows(Cad, each [Tipo] = "Parâmetro" and [Codigo] = "InicioDiaOperacional") in if Table.IsEmpty(L) then null else L{0}[Valor],
    HoraIni = try Number.FromText(Text.Start(HoraTxt, 2)) otherwise 22,
    HoraIniOk = if HoraIni = null or HoraIni < 0 or HoraIni > 23 then 22 else HoraIni,
    Hoje = if Time.Hour(DateTime.Time(Agora)) >= HoraIniOk then Date.AddDays(DateTime.Date(Agora), 1) else DateTime.Date(Agora),
    Tabela = #table(
        type table [AtualizadoEm = datetime, Hoje = date, HoraInicioDia = number, SalasPlanejadasDia = number, JanelaAderenciaCurta = number, JanelaAderenciaLonga = number, Fuso = number],
        {{Agora, Hoje, HoraIniOk, Valor("SalasPlanejadasDia", 7), Valor("JanelaAderenciaCurta", 7), Valor("JanelaAderenciaLonga", 31), FusoHorario}}
    )
in
    Tabela
