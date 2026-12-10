let
    Fonte = SharePoint.Tables("https://empresa.sharepoint.com/sites/processos", [Implementation = "2.0", ViewMode = "All"]),
    Cad0 = Fonte{[Title = "lstCadastros"]}[Items],
    Col = (cands) => List.First(List.Select(cands, each Table.HasColumns(Cad0, _)), null),
    Sel = Table.SelectColumns(Cad0, {Col({"field_1", "Tipo"}), Col({"field_2", "Codigo"}), Col({"field_3", "Valor"}), Col({"field_5", "Ordem"}), Col({"field_6", "Ativo"})}),
    Ren = Table.RenameColumns(Sel, List.Zip({Table.ColumnNames(Sel), {"Tipo", "Codigo", "Valor", "Ordem", "Ativo"}})),
    Txt = (v) => if v = null then null else if v is record then Text.Trim(Text.From(Record.FieldOrDefault(v, "Value", null))) else Text.Trim(Text.From(v)),
    Cad = Table.TransformColumns(Ren, {{"Tipo", Txt, type nullable text}, {"Codigo", Txt, type nullable text}, {"Valor", Txt, type nullable text},
        {"Ordem", each try Number.From(_) otherwise null, type nullable number}, {"Ativo", each _ <> false, type logical}}),
    Final = Cad
in
    Final
