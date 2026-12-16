# Central de Chamados — Produto

## Problema e objetivo

Pedidos internos de suporte feitos por mensagens dispersas dificultam identificar o responsável, acompanhar o atendimento e consultar a solução.

A Central de Chamados reúne abertura, triagem, atendimento, comunicação e histórico. Também oferece um laboratório de prática com casos fictícios para treinar o trabalho de atendente de suporte. O projeto demonstra competências de desenvolvimento e raciocínio de suporte, sem alegar uso real, impacto ou métricas não comprovados.

## Usuários e permissões

| Perfil | Pode fazer |
| --- | --- |
| Solicitante | Entrar, criar chamados, consultar os próprios chamados e comentar enquanto estiverem ativos |
| Atendente | Entrar, consultar todos os chamados, assumir e triar chamados, responder publicamente, registrar notas internas, resolver os chamados sob sua responsabilidade e praticar em casos simulados |

Cada conta possui um único perfil, definido previamente. O usuário não pode escolher ou alterar seu perfil. Atendentes não criam chamados neste escopo.

## Escopo

- Login e logout.
- Criação, listagem e detalhe de chamados.
- Triagem por impacto e urgência, com prioridade calculada pelo servidor.
- Atribuição ao próprio atendente e resolução.
- Respostas públicas, notas internas e histórico com permissões por visibilidade.
- Busca, filtros e paginação no servidor.
- Modo de treino com casos fictícios, tentativas persistidas e devolutiva baseada em critérios explícitos.
- Interface responsiva, acessível e com estados de carregamento, vazio, erro e confirmação.
- Persistência em PostgreSQL, autorização no servidor e testes automatizados.
- Demonstração com contas e dados fictícios.

## Dados do domínio

| Tipo | Informações principais |
| --- | --- |
| User | Identificador, nome, e-mail, perfil, criação e atualização |
| Ticket | Identificador, título, descrição, categoria, impacto, urgência, prioridade calculada, origem, status, solicitante, responsável opcional, resolução opcional e datas |
| Comment | Identificador, chamado, autor, conteúdo, visibilidade pública ou interna e criação |
| TicketHistory | Identificador, chamado, autor, ação, dados da alteração e criação |
| TrainingScenario | Caso fictício, contexto, fatos liberáveis, objetivos, dificuldade e critérios de avaliação |
| TrainingAttempt | Atendente, cenário, chamado simulado, decisões tomadas, devolutiva e datas |
| Status | Aberto, Em atendimento, Resolvido |
| Impact / Urgency | Baixo, Médio, Alto |
| Priority | P1 Crítica, P2 Alta, P3 Normal, P4 Baixa; calculada a partir de impacto e urgência |

Categorias: Acesso e permissões, Equipamentos, Sistemas e Outros.

Dados secretos de autenticação não pertencem à representação pública de User. Senhas e tokens de sessão não devem aparecer em respostas ou logs.

### Validação

Aplicar os limites após remover espaços no início e no fim. Texto composto apenas de espaços é inválido.

| Campo | Regra |
| --- | --- |
| Título | Obrigatório; 5 a 120 caracteres |
| Descrição | Obrigatória; 20 a 5.000 caracteres |
| Categoria | Obrigatória; valor permitido |
| Impacto e urgência | Obrigatórios no relato inicial; valores permitidos |
| Comentário | 1 a 2.000 caracteres |
| Resolução | 10 a 5.000 caracteres; obrigatória para resolver |

Conteúdo textual é texto simples, sem execução de HTML. O cliente não envia uma prioridade confiável: o servidor calcula o valor pela matriz definida abaixo. Prioridade não implica prazo ou SLA.

### Matriz inicial de prioridade

Esta é uma regra didática do projeto, configurável futuramente conforme a política de uma organização; não representa um SLA nem um padrão universal.

| Impacto / Urgência | Alta | Média | Baixa |
| --- | --- | --- | --- |
| Alto | P1 Crítica | P2 Alta | P3 Normal |
| Médio | P2 Alta | P3 Normal | P4 Baixa |
| Baixo | P3 Normal | P4 Baixa | P4 Baixa |

Impacto representa quantas pessoas ou processos estão afetados e a importância do serviço. Urgência representa quanto tempo é seguro aguardar antes de agir. O solicitante informa uma estimativa; o atendente responsável pode corrigir impacto e urgência após investigar. O servidor recalcula a prioridade e registra os valores anteriores e novos no histórico.

Para tornar a matriz utilizável nos exercícios, o guia inicial considera **impacto alto** quando vários usuários ou um processo crítico estão parados; **médio** quando uma equipe ou função importante está limitada; e **baixo** quando o efeito é localizado e há alternativa razoável. **Urgência alta** pede ação imediata; **média** permite uma janela curta de investigação; e **baixa** pode ser agendada. Cada cenário deve fornecer fatos suficientes para justificar sua classificação.

## Fluxos

### Login

Informar e-mail e senha → servidor remove espaços externos e converte o e-mail para minúsculas antes da busca → valida credenciais → estabelece sessão → abre área do perfil. A mesma conta é reconhecida sem diferença entre maiúsculas e minúsculas no e-mail. Credenciais inválidas recebem mensagem genérica. Logout invalida o acesso pela sessão anterior.

### Abertura

Solicitante preenche formulário com impacto e urgência percebidos → servidor valida sessão, perfil e dados, ignora qualquer prioridade manipulada e calcula a prioridade → grava chamado operacional Aberto, sem responsável, e histórico de abertura em uma transação → mostra o detalhe.

### Acompanhamento

Solicitante consulta seus chamados → ajusta busca e filtros → abre o detalhe → consulta responsável, status, comentários, histórico e resolução → pode comentar enquanto o chamado estiver ativo.

### Atendimento

Atendente consulta a fila com P1 antes de P2, P3 e P4; dentro de cada prioridade, o chamado mais antigo aparece primeiro → abre um chamado disponível → confirma Assumir → servidor atribui a ele e inicia o atendimento → responsável investiga, ajusta impacto/urgência se necessário, responde ao solicitante ou registra nota interna e informa a resolução → confirma Resolver → servidor grava resolução, data, status e histórico.

### Modo de treino

Atendente abre o Laboratório de prática → escolhe um caso fictício → recebe a descrição inicial e conduz um chamado simulado pelo mesmo fluxo de atendimento → toma decisões de triagem, usa resposta pública e nota interna, e registra uma resolução → conclui a tentativa → recebe comparação com critérios do caso, pistas e pontos para revisar.

Os fatos que ainda não foram descobertos e os critérios de avaliação ficam no servidor até o momento apropriado. A primeira versão avalia decisões estruturadas e etapas concluídas; não atribui nota automática à qualidade de texto livre nem usa IA. Exercícios e tentativas são persistidos e separados das filas, buscas e contagens operacionais.

## Regras de negócio

### Acesso

- Solicitantes acessam somente seus chamados, inclusive comentários e histórico.
- Atendentes podem consultar todos os chamados.
- Somente atendentes autenticados podem iniciar e consultar suas próprias tentativas de treino; solicitantes não acessam o laboratório.
- Chamados de treino nunca aparecem em fila, busca, paginação ou contagens operacionais.
- Notas internas e os respectivos eventos de histórico nunca são retornados a solicitantes, inclusive por URL, API, Server Action, busca ou contagem.
- Sessão validada determina usuário, perfil e autoria. Dados enviados pelo navegador não concedem permissões.
- URL direta, Server Action e Route Handler devem aplicar as mesmas restrições.
- Consultas, contagens e paginação também respeitam a visibilidade.

### Status e responsabilidade

| Origem | Ação | Permissão | Destino |
| --- | --- | --- | --- |
| Aberto, sem responsável | Assumir | Qualquer atendente | Em atendimento, com o próprio atendente como responsável |
| Em atendimento | Resolver com descrição válida | Atendente responsável | Resolvido, preservando responsável e resolução |
| Resolvido | Consultar | Autor solicitante e atendentes | Sem alteração |

- Todo chamado novo começa Aberto e sem responsável.
- Assumir é a única alteração permitida ao atendente que ainda não é responsável.
- Atribuição e início do atendimento são uma única operação.
- Não existe transição direta de Aberto para Resolvido.
- Chamados Em atendimento ou Resolvidos precisam de responsável.
- Resolver exige descrição válida e data de resolução.
- Não há retorno para Aberto, reabertura, transferência ou remoção do responsável.
- Título, descrição e categoria não podem ser editados após a abertura.
- O solicitante informa impacto e urgência percebidos; o servidor calcula prioridade exclusivamente pela matriz definida.
- Somente o atendente responsável pode ajustar impacto e urgência após iniciar o atendimento; cada ajuste registra antes/depois e a prioridade recalculada no histórico.
- Chamados resolvidos ficam disponíveis somente para consulta.

### Comentários

- Solicitante adiciona somente resposta pública nos próprios chamados Abertos ou Em atendimento.
- Atendente responsável adiciona resposta pública ou nota interna em chamados Em atendimento sob sua responsabilidade.
- Respostas públicas são visíveis ao solicitante dono e aos atendentes; notas internas são visíveis somente aos atendentes.
- O histórico apresentado ao solicitante omite notas internas e eventos que revelem sua existência.
- Comentários e notas não podem ser editados ou excluídos.
- Chamados resolvidos não recebem comentários.

### Treino e avaliação

- Os cenários usam nomes, serviços, equipamentos e dados inteiramente fictícios, sem credenciais ou dados pessoais reais.
- Uma tentativa registra atendente, cenário, decisões, comentários, estado final e devolutiva.
- As regras de status, triagem, atribuição e histórico do chamado são as mesmas no treino e no atendimento operacional.
- O modo e o contexto de treino são explícitos e toda consulta exige escopo; nenhum chamado ou resultado de treino entra em consultas operacionais.
- A devolutiva explica quais critérios estruturados foram atendidos, aponta pistas e oferece uma revisão guiada. Não se apresenta como certificação ou avaliação de empregabilidade.
- Texto livre de resposta/resolução fica registrado para reflexão do atendente, sem pontuação automática na primeira versão.

### Histórico, transações e concorrência

- Registrar abertura, atribuição com início do atendimento, alteração de impacto/urgência/prioridade, resposta pública, nota interna e resolução.
- Todo evento possui autor, data e ação. Mudanças de status registram origem e destino; atribuição identifica o responsável.
- O evento de comentário referencia o comentário e sua visibilidade sem precisar duplicar seu texto.
- O histórico é gerado pelo servidor e não permite edição ou exclusão pela aplicação.
- Alteração e histórico pertencem à mesma transação: ambos são gravados ou nenhum é.
- Duas tentativas simultâneas de assumir resultam em apenas um responsável e um evento de atribuição. A tentativa perdedora recebe mensagem de conflito.
- A validação do estado deve participar da operação atômica. Apenas consultar e depois atualizar sem proteção não atende à regra.
- Repetir uma resolução não sobrescreve o resultado nem duplica o evento.
- Comentário concorrente com resolução precisa respeitar a regra de que chamados resolvidos não recebem comentários; a estratégia transacional será validada com testes.

## Busca, filtros e paginação

- Busca por identificador exato ou trecho do título, sem distinção entre maiúsculas e minúsculas no título.
- Filtros combináveis por status, prioridade, impacto, urgência e categoria.
- Para atendentes: disponíveis, meus atendimentos e todos. Disponíveis são Abertos sem responsável; meus atendimentos filtra o responsável autenticado e pode ser combinado com status.
- Listas gerais: criação mais recente primeiro, com identificador como desempate estável. Fila do atendente: prioridade P1–P4 e, dentro da prioridade, criação mais antiga primeiro, com identificador como desempate estável.
- Dez chamados operacionais por página, consultados no servidor; resultados de treino pertencem ao Laboratório e têm paginação própria.
- Busca, filtros e página ficam na URL. Mudar os critérios retorna à primeira página.
- Parâmetros inválidos são validados e normalizados; páginas sem resultados exibem estado vazio e navegação para recuperação.

## Interface e acessibilidade

- Uso em celular e desktop, com navegação por teclado e foco visível.
- Área do solicitante prioriza abertura simples e acompanhamento; área do atendente prioriza fila, triagem, contexto e próxima ação.
- Campos com rótulos, erros associados e valores preservados após falhas de envio enquanto a página estiver aberta.
- Status e prioridade indicados por texto, além de cor.
- Resposta pública e nota interna têm seleção e rótulos distintos; a interface sinaliza claramente quem poderá ler o texto antes do envio.
- Modo de treino permanece identificado visualmente em todas as telas e na devolutiva, sem usar apenas cor para distingui-lo.
- A fila permite localizar primeiro prioridades mais altas e exibe impacto, urgência e status sem abrir cada chamado.
- Feedback de carregamento, sucesso, vazio e erro; erros recuperáveis permitem nova tentativa.
- Envios desabilitados enquanto pendentes, sem substituir a proteção no servidor.
- Confirmação antes de assumir ou resolver, com foco gerenciado; cancelar não altera dados.
- Mensagens de erro não expõem detalhes internos ou dados de outros usuários.

## Critérios de aceite

### Autenticação e acesso

- [ ] CA01 — Conta válida entra na área correspondente ao perfil.
- [ ] CA02 — Credenciais inválidas não criam sessão e recebem mensagem genérica.
- [ ] CA03 — Sessão ausente ou inválida impede consultas e alterações protegidas.
- [ ] CA04 — Logout impede novas operações com a sessão anterior.
- [ ] CA05 — Solicitante não consulta nem altera chamados de outro, inclusive por URL ou requisição manual.
- [ ] CA06 — Perfil e autoria enviados na requisição não modificam permissões ou autoria real.

### Criação

- [ ] CA07 — Dados válidos criam chamado Aberto, sem responsável, vinculado ao solicitante autenticado.
- [ ] CA08 — Dados inválidos não criam chamado nem histórico.
- [ ] CA09 — Chamado e histórico de abertura são persistidos atomicamente.
- [ ] CA10 — Atendente não cria chamado pelo fluxo do solicitante.

### Atendimento

- [ ] CA11 — Assumir atribui o chamado ao atendente e muda o status para Em atendimento, com histórico.
- [ ] CA12 — Tentativas concorrentes de assumir geram um responsável e um evento de atribuição.
- [ ] CA13 — Atendente não comenta nem resolve chamado de outro responsável.
- [ ] CA14 — O servidor rejeita Em atendimento sem responsável.
- [ ] CA15 — O servidor rejeita resolução de chamado Aberto ou sem descrição válida.
- [ ] CA16 — Responsável resolve chamado Em atendimento com texto, data e histórico.
- [ ] CA17 — Chamado Resolvido rejeita alterações e comentários, inclusive em operações concorrentes.
- [ ] CA18 — Repetir resolução não sobrescreve dados nem duplica histórico.

### Comentários e histórico

- [ ] CA19 — Solicitante comenta somente nos próprios chamados ativos.
- [ ] CA20 — Atendente comenta somente nos chamados que está atendendo.
- [ ] CA21 — Comentários inválidos ou não autorizados não são persistidos.
- [ ] CA22 — Comentário persistido tem autor, data e histórico correspondente.
- [ ] CA23 — Histórico tem ordenação cronológica estável e não permite edição ou exclusão.
- [ ] CA24 — Falha ao gravar histórico desfaz a alteração correspondente.

### Consulta e experiência

- [ ] CA25 — Busca, filtros e paginação funcionam juntos e respeitam a visibilidade.
- [ ] CA26 — Recarregar URL preserva os critérios da consulta.
- [ ] CA27 — Telas apresentam estados de carregamento, vazio e erro adequados.
- [ ] CA28 — Assumir e resolver exigem confirmação; cancelar não modifica dados.
- [ ] CA29 — Fluxos principais funcionam por teclado e em tela móvel.
- [ ] CA30 — Dados persistem após recarregar e entrar novamente, sem depender de LocalStorage.

### Qualidade e entrega

- [ ] CA31 — Lint, tipos e testes definidos passam no pipeline.
- [ ] CA32 — Testes cobrem permissões, transições, resolução obrigatória, atomicidade e concorrência.
- [ ] CA33 — Testes de interface cobrem validação, feedback e interações relevantes.
- [ ] CA34 — E2E cobre abertura, atendimento, respostas/notas internas, resolução, treino e acesso indevido.
- [ ] CA35 — Demonstração usa somente dados fictícios e contas sem privilégios externos.
- [ ] CA36 — Documentação informa entregas, comandos verificados e limitações reais; link de demonstração só aparece após publicação.

### Triagem e prioridade

- [ ] CA37 — A abertura recebe impacto e urgência; o servidor calcula prioridade pela matriz, mesmo se a requisição enviar uma prioridade diferente.
- [ ] CA38 — O atendente responsável pode ajustar impacto/urgência; prioridade é recalculada e antes/depois ficam no histórico na mesma transação.

### Respostas e notas internas

- [ ] CA39 — Solicitante cria apenas resposta pública nos próprios chamados ativos; atendente responsável cria resposta pública ou nota interna durante atendimento.
- [ ] CA40 — Solicitante não recebe conteúdo nem eventos de notas internas por detalhe, histórico, busca, paginação ou requisição direta.

### Laboratório de prática

- [ ] CA41 — Somente atendente autenticado inicia uma tentativa com cenário e dados fictícios.
- [ ] CA42 — A tentativa permite praticar triagem, resposta, nota interna, resolução e histórico usando as mesmas regras de domínio dos chamados.
- [ ] CA43 — Chamados e tentativas de treino não aparecem em listas, buscas, contagens ou métricas operacionais.
- [ ] CA44 — Fatos e critérios ainda não liberados permanecem no servidor e não são enviados antecipadamente ao navegador.
- [ ] CA45 — Ao concluir, o atendente recebe devolutiva vinculada a critérios do cenário; não existe nota automática de texto livre nem alegação de certificação.
- [ ] CA46 — Tentativas persistem e podem ser retomadas ou revisadas pelo próprio atendente; outro atendente não acessa a tentativa privada.

## Fora do escopo

- Cadastro público, recuperação de senha, administração de usuários e perfil administrador.
- Edição ou exclusão de chamados e comentários.
- Reabertura, transferência e múltiplos responsáveis.
- Anexos, edição ou exclusão de comentários.
- IA para conversar com o atendente ou pontuar texto livre.
- Notificações externas e atualização em tempo real.
- SLA, escalonamento, estado de espera do solicitante/terceiro e distribuição automática.
- Integrações externas, múltiplas organizações e relatórios de produtividade.
- Alegações de escala, disponibilidade, impacto ou métricas sem evidências.

## Referências consultadas

Estas plataformas servem como referência de padrões de operação; o projeto adota apenas os comportamentos descritos neste documento, sem alegar equivalência funcional.

- [Atlassian — tipos de solicitação](https://support.atlassian.com/jira-service-management-cloud/docs/what-are-request-types-in-itsm/): formulários orientados ao vocabulário de quem pede ajuda e classificação das solicitações.
- [Atlassian — filas](https://support.atlassian.com/jira-service-management-cloud/docs/what-are-queues/): triagem por filtros, status, responsável e prazo de serviço.
- [ServiceNow — criação de incidentes](https://www.servicenow.com/docs/r/it-service-management/incident-management/create-an-incident.html): registro de impacto, urgência, prioridade e responsável.
- [Zendesk — macros e comentários](https://support.zendesk.com/hc/en-us/articles/4408832783642-Building-macro-action-statements): ações reutilizáveis e distinção entre comentários públicos e privados.
- [Freshservice — automações de cenário](https://support.freshservice.com/support/solutions/articles/157144): agrupamento de ações repetitivas em uma operação explícita do atendente.

Pesquisa realizada em 8 de dezembro de 2026. Recursos e planos dos produtos podem mudar; as decisões do projeto são registradas acima e não dependem de alegações de mercado.
