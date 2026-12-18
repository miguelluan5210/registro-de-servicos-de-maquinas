# Registro de Serviços de Máquinas · Power Platform

Controle dos serviços das varredeiras que limpam as salas de uma área industrial. Substituí o relatório em planilha por um app em **Power Apps + SharePoint**, que funciona no computador e no celular, e por um relatório em **Power BI** pra acompanhar aderência, horas trabalhadas e falhas de lançamento.

> Versão de portfólio. Nomes de listas, endereços e fontes de dados foram trocados ou removidos, e os dados de exemplo são fictícios. Nas imagens, a marca da empresa, os códigos das máquinas e os nomes e e-mails das pessoas foram borrados.

**In English:** Service log for the sweeper machines that clean the rooms of an industrial area: a responsive Power Apps + SharePoint app (desktop and phone) with hour meter validation and a full audit trail, and a Power BI report on adherence, hours worked and missing entries. Portfolio version: names, data sources and data were replaced or removed.

![Tela inicial do app](assets/screenshots/01-app-inicio.png)


## O desafio técnico

Garantir que o horímetro conte a história certa. Cada serviço tem horímetro inicial e final, e um erro de digitação some no meio dos números. No app, cada lançamento é conferido contra o serviço anterior e o seguinte da mesma máquina, contra serviços no mesmo horário e contra o tempo de relógio. No BI, o Power Query ordena os serviços de cada máquina e calcula a lacuna de horímetro entre um serviço e o próximo, mostrando quantas horas a máquina trabalhou sem ninguém lançar.

---

## Sumário

- [O problema](#o-problema)
- [A solução](#a-solução)
- [Como funciona na prática](#como-funciona-na-prática)
- [Arquitetura](#arquitetura)
- [Decisões técnicas](#decisões-técnicas)
- [Tecnologias](#tecnologias)
- [Limitações conhecidas](#limitações-conhecidas)
- [Estrutura do repositório](#estrutura-do-repositório)
- [Autor](#autor)

---

## O problema

As varredeiras passam pelas salas em todos os turnos, e o registro era feito numa planilha. Com ela era difícil responder:

- quais salas já foram atendidas hoje e quais estão esperando?
- quantas horas cada máquina trabalhou no período?
- o horímetro lançado bate com o anterior, ou tem hora sem registro?
- teve falta de caixa durante o serviço, e quanto tempo?
- quem alterou um lançamento, quando e por quê?

## A solução

| Ferramenta | Papel |
|---|---|
| **App (Power Apps + SharePoint)** | Lançamento do serviço pelo operador, situação das salas e máquinas no dia, histórico com auditoria e cadastros |
| **BI (Power BI)** | Visão geral, aderência por sala e acompanhamento da operação no período |

## Como funciona na prática

1. O usuário entra pelo e-mail corporativo. O perfil vem de uma lista única de usuários, usada por todos os apps: **Operador**, **Supervisor** ou **Administrador**. Quem é só Consulta não entra neste app.
2. Na tela **Início**, vê as salas do dia (atendidas ou não, com o último lançamento de cada uma) e as máquinas no dia operacional.
3. Em **Novo serviço**, preenche na ordem: máquina, sala, horário, resultado (horímetros, avaliação, falta de caixa, basculamento) e quem operou. O app sugere o horímetro inicial a partir do último serviço da máquina.
4. Antes de salvar, o app mostra os **erros**, que bloqueiam, e os **avisos**, que pedem confirmação.
5. Em **Histórico**, o operador vê os próprios serviços e o supervisor vê todos, com filtros por máquina, sala, turno, operador e situação. Cada registro mostra a auditoria das alterações.
6. Em **Cadastros**, o administrador mantém usuários (buscando na base de funcionários), máquinas, salas e parâmetros.
7. No **Power BI**, a gestão acompanha performance por dia, aderência por sala, horas por máquina, serviços por operador e os alertas.

| App no celular | BI · Visão geral |
|---|---|
| ![Celular](assets/screenshots/02-app-celular.png) | ![BI](assets/screenshots/03-bi-visao-geral.png) |

O app se adapta ao tamanho da tela: menu lateral no computador e barra de abas embaixo no celular.

## Arquitetura

```mermaid
flowchart LR
    U([Operadores e supervisores]) --> APP[Power Apps<br/>4 telas]
    APP <-->|Patch · leitura| SP[(SharePoint<br/>serviços · cadastros<br/>usuários · auditoria)]
    APP -.->|nome, e-mail, matrícula| FUNC[(Base de funcionários)]
    T((timer 15 s)) -.->|relê e compara| SP
    SP --> PBI[Power BI<br/>visão geral · aderência · operação]
    G([Gestão]) --> PBI
```

Listas e colunas em [`docs/modelo-de-dados.md`](docs/modelo-de-dados.md).

## Decisões técnicas

**1. Dia operacional, não dia do calendário.** O dia operacional começa às 22h do dia anterior, junto com o turno da noite. Um serviço das 23h20 conta pro dia seguinte. O horário de início é um parâmetro do cadastro, e o app e o BI usam a mesma regra.

**2. Erros e avisos separados.** Erro bloqueia: falta de campo, horímetro final menor que o inicial, serviço da mesma máquina no mesmo horário, horímetro inicial menor que o final do serviço anterior ou horímetro final maior que o inicial do serviço seguinte. Aviso pede confirmação: horas de horímetro sem lançamento desde o serviço anterior, falta de caixa fora do horário do serviço e diferença entre horímetro e relógio acima do limite configurado.

**3. Nada é apagado.** Cancelar um serviço só muda a situação pra Cancelado, com motivo obrigatório. Ele sai dos indicadores, mas continua no histórico. Toda criação, edição e cancelamento grava uma linha na lista de auditoria; na edição, uma linha por campo alterado, com o valor anterior, o novo e o motivo.

**4. Regras de edição por perfil.** O operador só edita os próprios lançamentos, dentro de um prazo em horas configurável. O supervisor corrige qualquer um e pode lançar por outro operador. Só o administrador mexe nos cadastros, e o app não deixa ele tirar o próprio acesso.

**5. Duplicidade barrada na lista.** O título de cada serviço é `máquina|início`, com valor único na lista. Se dois lançamentos iguais chegarem juntos, o segundo é recusado e o app traduz o erro pra uma mensagem clara.

**6. Parâmetros no cadastro, não no código.** Início do dia operacional, salas planejadas por dia, janelas de aderência, limite de diferença entre horímetro e relógio e prazo de edição ficam numa lista. O app e o BI leem dali. No app, um parâmetro vazio fica pendente em vez de virar um número inventado; no BI, ele cai no valor que a planilha antiga usava.

**7. Sincronização sem piscar.** Um timer de 15 s relê as listas e compara uma assinatura `ID:Modificado`. A tela só atualiza se algo mudou, e nunca enquanto o usuário está gravando. Se o perfil do usuário muda, aparece um aviso. Sem conexão, o app mostra uma faixa e bloqueia a gravação.

**8. Lacuna de horímetro no Power Query.** Na consulta de serviços, agrupo por máquina, ordeno por início e comparo o horímetro inicial de cada serviço com o final do anterior. A diferença vira uma coluna, e o BI soma as horas e conta os serviços com lacuna.

**9. Consulta que avisa quando a lista muda.** O Power Query aceita o nome interno ou o de exibição de cada coluna do SharePoint. Se uma coluna essencial sumir, a atualização para com um erro dizendo qual, em vez de mostrar número errado. Colunas novas ainda não criadas entram vazias.

## Tecnologias

| Ferramenta | Como usei |
|---|---|
| **Power Apps** (canvas) | 4 telas, fórmulas nomeadas, layout responsivo pra celular e computador |
| **Power Fx** | Validação em tabela de regras, `Patch` com tratamento de erro, auditoria campo a campo, coleções de sincronização |
| **SharePoint Online** | Listas de serviços, cadastros, usuários e auditoria |
| **Power BI** | 3 páginas e 38 medidas: aderência, performance, horas, avaliação, falta de caixa e alertas |
| **Power Query** | Leitura resiliente das listas, uma linha por sala atendida, calendário e lacuna de horímetro por máquina |

## Limitações conhecidas

- O app precisa de conexão pra lançar.
- As salas são colunas Sim/Não na lista de serviços. Uma sala nova precisa de coluna nova, além do cadastro.
- O SharePoint não tem transação: se o serviço grava e a auditoria não, o app avisa, mas não desfaz o serviço.

## Estrutura do repositório

```
├── README.md
├── src/                      código anonimizado (veja src/README.md)
│   ├── powerapps/            telas do app em Power Fx (.pa.yaml)
│   └── powerbi/              medidas DAX e consultas Power Query
├── assets/screenshots/       telas do app e do BI (borradas)
├── docs/
│   └── modelo-de-dados.md    listas e colunas
└── examples/
    └── dados_ficticios/      CSVs fictícios no formato das listas
```

Os arquivos originais (o app exportado e o arquivo do Power BI) não estão aqui, porque pertencem à empresa. O código em `src/` foi tirado deles, com conexões, endereços, e-mails e nomes trocados por valores genéricos.

## Autor

**Miguel Santos.** Estudante de Química Industrial e estagiário de Engenharia de Processos na indústria. Trabalho entre processo e dados, com Power Platform, Power BI e SQL.

Desenvolvi o app e o BI: telas, regras de validação e auditoria, perfis, modelo de dados e indicadores.

[LinkedIn](https://www.linkedin.com/in/miguellsantos) · [GitHub](https://github.com/miguelluan5210)
