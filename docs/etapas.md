# Etapas e checklist de execução

Trabalhar uma etapa por vez. Antes de editar, apresentar objetivo, arquivos envolvidos e decisão técnica. Depois, explicar o fluxo de dados, os trechos importantes e as verificações realizadas. O autor executa stage, commit, push, merge e deploy manualmente.

Os caminhos abaixo são previstos e podem ser refinados antes da implementação. Nenhum checklist implica que a funcionalidade já exista.

## 1. Documentar o produto

**Objetivo:** fechar escopo e regras antes de criar código.

**Arquivos:** `docs/README.md`, `docs/produto.md`, `docs/arquitetura.md`, `docs/etapas.md`, `docs/processo.md`.

- [x] Registrar problema, usuários, escopo e fluxos.
- [x] Definir permissões, transições e critérios de aceite.
- [x] Registrar stack, arquitetura, etapas e Kanban.
- [x] Identificar itens fora do escopo e decisões pendentes.
- [x] Revisar a documentação com o autor do projeto.
- [x] Autor realizar o commit manual da documentação (`281e876`).

**Verificação:** coerência entre regras, critérios, roadmap e links locais. Não há testes de aplicação nesta etapa.

**Fluxo de dados:** apenas descrito; nenhum dado é enviado ou persistido.

## 2. Criar a base do projeto

**Objetivo:** ter uma base executável e verificável.

**Arquivos previstos:** manifesto e lock de dependências, configurações do Next.js, TypeScript, ESLint e Tailwind, `.gitignore`, `src/app/`, README inicial.

- [x] Registrar versões adotadas e a pendência de compatibilidade/manutenção do ESLint.
- [x] Criar Next.js com App Router e TypeScript estrito.
- [x] Configurar Tailwind CSS e ESLint.
- [x] Criar scripts de desenvolvimento, lint, typecheck e build.
- [x] Iniciar `src/app`; domínios serão criados quando houver funcionalidades.
- [x] Documentar requisitos e comandos locais disponíveis.
- [x] Verificar que segredos e arquivos gerados não serão versionados.

**Verificação:** instalar pelo lock, executar lint, typecheck e build; iniciar a aplicação localmente.

**Fluxo de dados:** navegador solicita uma rota → Next.js renderiza a página inicial. PostgreSQL e esquema Prisma já existem localmente, mas as telas ainda não leem nem gravam no banco.

## 3. Criar layout e estados visuais

**Objetivo:** estabelecer navegação e componentes reutilizáveis.

**Arquivos previstos:** layouts e páginas em `src/app/`, estilos e `src/components/`.

- [x] Criar a estrutura responsiva base, navegação e componentes reutilizáveis de interface.
- [ ] Conectar a navegação às rotas e permissões reais de cada perfil.
- [x] Criar campos, botões, cards, badge e estados visuais reutilizáveis.
- [ ] Criar confirmação acessível para ações que alteram dados.
- [x] Criar estados reutilizáveis de carregamento, vazio e erro, com testes de componentes.
- [ ] Integrar os estados às consultas e aos envios reais, incluindo envio pendente.
- [ ] Verificar rótulos, foco, contraste e navegação por teclado em celular e desktop.
- [ ] Usar dados fictícios temporários claramente identificados, sem simular persistência real.
- [ ] Usar Client Components apenas onde houver interação.

**Verificação:** lint, tipos, build e testes dos componentes existentes. A revisão visual, responsiva e de acessibilidade ainda precisa ser feita; os componentes ainda não representam fluxos persistidos.

**Fluxo de dados:** navegação → página → componentes. Dados temporários ainda não representam registros no banco.

## 4. Modelar banco e migrações

**Objetivo:** persistir o domínio com integridade.

**Arquivos previstos:** `prisma/`, módulo de banco em `src/lib/`, `.env.example`, documentação local e testes de integração.

- [x] Configurar PostgreSQL local com Docker Compose.
- [ ] Configurar PostgreSQL isolado para testes.
- [x] Configurar Prisma ORM 7.10.1, o adaptador PostgreSQL e a geração do Prisma Client.
- [x] Modelar User, Ticket, Comment, TicketHistory e os enums do domínio.
- [x] Definir relações, nulabilidade, restrições e índices iniciais.
- [x] Criar migração inicial versionada e aplicá-la ao banco local vazio.
- [x] Adicionar restrições `CHECK` para e-mail canônico, limites de texto e combinações válidas de status, responsável e resolução; aplicar no banco local.
- [ ] Testar rejeição de dados inválidos e integridade referencial em PostgreSQL isolado.
- [ ] Evoluir o esquema de Ticket para impacto, urgência e prioridade P1–P4 calculada pelo servidor.
- [ ] Adicionar histórico de triagem com valores anteriores/novos de impacto, urgência e prioridade.
- [ ] Modelar visibilidade pública/interna de comentários e origem `OPERATIONAL`/`PRACTICE` dos chamados.
- [ ] Modelar cenários e tentativas de treino, incluindo relações, isolamento e índices necessários.
- [ ] Criar seed inicial fictício e reproduzível.
- [x] Documentar variáveis sem valores secretos.

**Verificação:** esquema validado, Prisma Client gerado, migração inicial aplicada ao PostgreSQL local vazio e nova migração de restrições aplicada. Testes de rejeição de dados inválidos e integridade referencial em banco isolado permanecem pendentes.

**Fluxo de dados:** scripts locais → Prisma → PostgreSQL. A interface ainda não precisa consumir o banco.

## 5. Implementar autenticação e autorização

**Objetivo:** identificar usuários e proteger operações.

**Arquivos previstos:** `src/domains/auth/`, `src/domains/users/`, páginas de login, integração da biblioteca de autenticação e seed.

- [ ] Validar e registrar a escolha da biblioteca de autenticação.
- [ ] Implementar login, sessão e logout.
- [ ] Normalizar e-mails (espaços removidos e minúsculas) antes de persistir e autenticar; testar unicidade sem diferença de caixa.
- [ ] Armazenar senhas com hash adequado.
- [ ] Proteger páginas, consultas e mutações no servidor.
- [ ] Obter perfil e autoria a partir da sessão.
- [ ] Impedir alteração de perfil pela requisição.
- [ ] Testar credenciais inválidas, expiração ou sessão inválida, logout e restrições de perfil.

**Verificação:** CA01–CA04 e CA06; parte de CA05 será concluída junto das consultas de chamados. Executar verificações estáticas e testes aplicáveis.

**Fluxo de dados:** formulário → biblioteca no servidor → credenciais e usuário → sessão protegida → página autorizada.

## 6. Criar, listar e detalhar chamados

**Objetivo:** entregar o primeiro fluxo completo do solicitante.

**Arquivos previstos:** `src/domains/tickets/`, páginas de listagem, criação e detalhe; testes correspondentes.

- [ ] Validar formulário com Zod no servidor.
- [ ] Receber impacto e urgência; calcular prioridade no domínio, sem confiar no valor enviado pelo cliente.
- [ ] Criar chamado operacional Aberto e histórico na mesma transação.
- [ ] Implementar listagem e detalhe respeitando visibilidade.
- [ ] Exibir responsável, status, categoria, prioridade e datas.
- [ ] Tratar dados inválidos, registro inexistente e acesso indevido.
- [ ] Integrar estados visuais aos dados reais.
- [ ] Remover dados temporários das telas entregues.

**Verificação:** CA05, CA07–CA10, CA30 e CA37; testar leitura cruzada entre solicitantes, prioridade enviada adulterada e rollback da criação.

**Fluxo de dados:** envio → sessão e Zod → domínio → transação de chamado e histórico → PostgreSQL → detalhe atualizado.

## 7. Implementar atendimento e resolução

**Objetivo:** permitir atendimento consistente por um único responsável.

**Arquivos previstos:** comandos do domínio tickets, ações de assumir e resolver, confirmações e testes de integração.

- [ ] Assumir e iniciar atendimento em operação atômica.
- [ ] Permitir ao responsável atualizar impacto/urgência e recalcular prioridade em uma transação com histórico.
- [ ] Restringir resolução ao responsável.
- [ ] Exigir descrição válida para resolver.
- [ ] Gravar resolução, data e histórico na mesma transação.
- [ ] Rejeitar transições inválidas e operações repetidas incompatíveis.
- [ ] Tratar disputa entre atendentes e tela desatualizada.
- [ ] Confirmar ações e atualizar os dados exibidos após sucesso.

**Verificação:** CA11–CA18, CA28 e CA38, exceto partes de comentários concluídas na etapa 8; integração com PostgreSQL para concorrência e atomicidade.

**Fluxo de dados:** confirmação → sessão → autorização e estado atual → atualização condicional/transacional e histórico → resposta ou conflito → interface atualizada.

## 8. Implementar comentários, histórico, consultas e treino

**Objetivo:** completar acompanhamento, organizar a fila e oferecer prática segura para atendentes.

**Arquivos previstos:** consultas e comandos de tickets, componentes de resposta pública/nota interna, filtros, paginação e `src/domains/training/`.

- [ ] Adicionar comentários com autoria e histórico atômicos.
- [ ] Distinguir resposta pública de nota interna e aplicar visibilidade no servidor em detalhe, histórico, busca, paginação e contagens.
- [ ] Aplicar permissões e bloqueio após resolução, inclusive sob concorrência.
- [ ] Exibir histórico cronológico completo.
- [ ] Criar cenários fictícios reproduzíveis com contexto, pistas liberáveis e critérios de avaliação explícitos.
- [ ] Iniciar tentativas de prática isoladas, persistir decisões e reaproveitar as regras do domínio de tickets.
- [ ] Permitir que o atendente retome ou revise somente as próprias tentativas concluídas/em andamento.
- [ ] Manter chamados e contagens de treino fora de toda consulta operacional; restringir tentativas ao atendente autor.
- [ ] Liberar fatos progressivamente e avaliar decisões estruturadas no servidor, sem pontuar texto livre ou alegar certificação.
- [ ] Exibir devolutiva com critérios atendidos, pistas e revisão guiada.
- [ ] Implementar busca por identificador e título.
- [ ] Implementar filtros combináveis e filtros do atendente.
- [ ] Implementar paginação de 10 itens e contagens autorizadas.
- [ ] Preservar critérios na URL e voltar à página 1 ao alterá-los.
- [ ] Tratar parâmetros inválidos e ausência de resultados.

**Verificação:** completar CA13, CA17, CA19–CA26 e CA39–CA46; testar combinação de filtros, isolamento, visibilidade de notas e separação entre treino e operação.

**Fluxo de dados:** comentário → comando autorizado → comentário e histórico no banco. Filtros → URL validada → consulta paginada no servidor → lista autorizada.

## 9. Consolidar testes, acessibilidade e CI

**Objetivo:** tornar a qualidade reproduzível. Testes das funcionalidades começam nas etapas anteriores.

**Arquivos previstos:** ampliar a configuração Vitest e os testes existentes, configurar testes de integração, Playwright, `tests/`, `.github/workflows/` e documentação de comandos.

- [ ] Ampliar a cobertura Vitest para regras críticas do domínio.
- [ ] Ampliar os testes React Testing Library para formulários, confirmações e estados pendentes.
- [ ] Verificar transações, concorrência, visibilidade e isolamento treino/operação em PostgreSQL isolado.
- [ ] Cobrir fluxos de ambos os perfis com Playwright.
- [ ] Cobrir tentativa de acesso indevido, filtragem de notas internas e isolamento do modo de treino em E2E.
- [ ] Revisar teclado, foco, rótulos, mensagens e responsividade.
- [ ] Criar CI com instalação pelo lock, lint, tipos, testes e build.
- [ ] Preparar banco e dados de teste reproduzíveis no CI.
- [ ] Separar segredos e ambientes; não usar banco de demonstração em testes.
- [ ] Documentar resultados reais e eventuais limitações.

**Verificação:** CA27–CA46 e revisão dos critérios anteriores. Confirmar a execução do pipeline após o autor enviar as alterações ao GitHub.

**Fluxo de dados:** testes simulam interações e requisições → aplicação de teste → banco isolado → asserções sobre resultados e efeitos persistidos.

## 10. Preparar publicação e documentação final

**Objetivo:** disponibilizar uma demonstração segura e apresentar evidências do projeto.

**Arquivos previstos:** README da raiz, instruções de publicação, `.env.example`, seed de demonstração e configurações do provedor escolhido.

- [ ] Selecionar hospedagem e registrar limitações/custos conhecidos.
- [ ] Preparar variáveis, migrações e procedimento de publicação.
- [ ] Preparar dados fictícios e contas de demonstração.
- [ ] Definir reposição dos dados e proteção contra abuso.
- [ ] Autor executar deploy e operações de produção manualmente.
- [ ] Verificar fluxos principais no ambiente publicado com dados fictícios.
- [ ] Publicar README curto com problema, solução e link real da demonstração.
- [ ] Incluir funcionalidades, stack, arquitetura e decisões importantes.
- [ ] Documentar execução local, testes e comandos conferidos.
- [ ] Informar limitações reais e próximos passos.
- [ ] Incluir portfólio, LinkedIn e repositórios principais quando fornecidos.
- [ ] Usar GIF ou imagens somente se ajudarem a explicar o fluxo.
- [ ] Revisar todos os critérios e remover alegações sem evidência.

**Verificação:** CA35–CA36, instalação local seguindo o README, verificações de qualidade e teste de fumaça após deploy manual.

**Fluxo de dados:** navegador → aplicação hospedada → autorização no servidor → PostgreSQL da demonstração → resposta. Publicação é uma ação manual do autor.
