# Modelo de dados

Os nomes das listas foram trocados por nomes genéricos; as colunas são as do projeto.

## SharePoint

### lstServicos

Um item por serviço da varredeira.

| Coluna | Tipo | Uso |
|---|---|---|
| Title | texto (único) | `máquina|início`, barra lançamento duplicado |
| DataOperacional | data | dia operacional (começa às 22h do dia anterior) |
| Maquina | texto | código da máquina |
| Turno | escolha | 22x06, 06x14 ou 14x22, calculado pelo horário de início |
| Inicio, Fim | data e hora | horário do serviço |
| HorimetroInicial, HorimetroFinal | número | leitura do horímetro |
| Sala_2 … Sala_7, Sala_5A, Sala_5B | sim/não | sala atendida (uma por lançamento) |
| PilotoNome, PilotoEmail | texto | operador da máquina |
| Avaliacao | escolha | Bom, Regular ou Ruim |
| JustificativaAvaliacao | texto | obrigatória quando não é Bom |
| ResponsavelSalaNome, ResponsavelSalaMatricula | texto | responsável da sala (opcional) |
| FaltaCaixa, FaltaCaixaInicio, FaltaCaixaFim | sim/não, data e hora | falta de caixa e o horário dela |
| Basculamento | escolha | Caixa ou Descarte (opcional) |
| Observacao | texto | ocorrências. Quando basculou no descarte, começa com o número do ticket |
| Situacao | escolha | Ativo ou Cancelado |
| MotivoCancelamento | texto | obrigatório no cancelamento |
| CriadoPorEmail, AlteradoPorEmail | texto | quem lançou e quem alterou |

### lstCadastros

Máquinas, salas e parâmetros numa lista só, separados pela coluna `Tipo`.

| Coluna | Uso |
|---|---|
| Tipo | Máquina, Sala ou Parâmetro |
| Codigo | código da máquina, da sala ou do parâmetro |
| Valor | valor do parâmetro |
| Ordem | ordem de exibição |
| Ativo | desativado some dos botões, mas fica no histórico |

Parâmetros: `InicioDiaOperacional`, `SalasPlanejadasDia`, `JanelaAderenciaCurta`, `JanelaAderenciaLonga`, `LimiteDifHorimetroRelogio`, `PrazoEdicaoOperadorHoras`.

### lstUsuariosApps

Lista única de usuários, a mesma dos outros apps: a pessoa é cadastrada uma vez só e o perfil vale pra todos.

| Coluna | Para que serve |
|---|---|
| `Title`, `Email`, `Matricula` | Quem é. O e-mail é o mesmo do login |
| `Perfil` | ADMIN, LANCADOR ou CONSULTA, igual em todos os apps |
| `Gerência` | Usada pelo app de estoque |
| `Salas` | Salas da pessoa (`0` = todas, ou `2;4`) |
| `Ativo` | Inativo perde a permissão |
| `SupVarredeira` | Marca quem é supervisor neste app |

Neste app, ADMIN é Administrador, LANCADOR é Operador (ou Supervisor, se tiver a marca) e CONSULTA não entra.

### lstAuditorias

| Coluna | Uso |
|---|---|
| Title | lista de origem |
| RegistroID | ID do serviço |
| Acao | Criação, Edição ou Cancelamento |
| Campo, ValorAnterior, ValorNovo | uma linha por campo alterado na edição |
| Motivo | motivo da alteração ou do cancelamento |
| UsuarioEmail, DataHora | quem fez e quando |

### BaseFuncionarios

Base de funcionários ativos, só leitura. O cadastro de usuários busca nome, e-mail e matrícula nela.

## Power BI

| Tabela | Origem | Uso |
|---|---|---|
| Servicos | lstServicos | fato: um serviço por linha, com horas de horímetro, horas de relógio, falta de caixa e lacuna de horímetro |
| ServicoSala | Servicos | uma linha por sala atendida em cada serviço |
| dCalendario | Power Query | do primeiro lançamento até o dia operacional de hoje |
| dMaquina | lstCadastros | máquinas, incluindo as que aparecem em lançamento mas não estão no cadastro |
| dSala | lstCadastros | salas |
| dTurno | Power Query | os três turnos |
| Config | lstCadastros | parâmetros e o dia operacional de hoje |

Relações: `Servicos` → `dCalendario`, `dMaquina` e `dTurno`; `ServicoSala` → `Servicos` e `dSala`.
