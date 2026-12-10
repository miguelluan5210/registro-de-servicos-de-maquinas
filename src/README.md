# src/ — código anonimizado

Aqui está o código do projeto, tirado direto dos arquivos que uso no trabalho. Troquei por valores genéricos tudo que identifica a empresa: endereços do SharePoint, nomes de listas e views, e-mails, códigos de máquina e o nome do sistema interno de descarte. A lógica está igual à original.

## Por onde começar

- `powerapps/scrServico.pa.yaml`: o botão de salvar (`btnSalvarSrv`), com a tabela de erros e avisos, a conferência do horímetro contra os serviços vizinhos da máquina e a auditoria campo a campo
- `powerbi/power-query/Servicos.pq`: a leitura resiliente da lista e o cálculo da lacuna de horímetro por máquina
- `powerbi/medidas.dax`: `Aderência`, `Performance` e `Salas aguardando hoje`
- `powerapps/scrInicio.pa.yaml`: o timer de 15 s que sincroniza os dados sem recarregar a tela

## powerapps/

Telas do app em Power Fx (.pa.yaml).

- `App.pa.yaml`: paleta, perfis, menu, dia operacional e situação das salas e máquinas no dia
- `scrCadastros.pa.yaml`: usuários (com busca na base de funcionários), máquinas, salas e parâmetros
- `scrHistorico.pa.yaml`: histórico com filtros, detalhe do registro, auditoria e cancelamento
- `scrInicio.pa.yaml`: tela inicial, carregamento do usuário e sincronização
- `scrServico.pa.yaml`: lançamento e edição de serviço

## powerbi/

Medidas DAX e consultas Power Query.

- `medidas.dax`: todas as medidas
- `power-query/`: uma consulta por tabela do modelo, mais `Cadastros` (base dos cadastros) e o parâmetro `FusoHorario`

O código não roda sozinho: depende das listas e das conexões da empresa, que não estão aqui.
