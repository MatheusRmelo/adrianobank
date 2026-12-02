# ADR 10: Flavors, certificate pinning e observabilidade

**Flavors.** Dois flavors Android: `dev` (pacote `.dev`, nome "AdrianoBank Dev", dados simulados) e `prod`. Pacotes diferentes permitem ter os dois instalados e mantêm banco, chave e preferências separados. O flavor não substitui o arquivo de ambiente: ele define o aplicativo, e `env/*.json` define as chaves. Para impedir a combinação errada, `prod` com `APP_ENV=dev` é recusado na inicialização. iOS e desktop não têm flavor; usam só o arquivo de ambiente.

**Certificate pinning.** A conexão com a CoinGecko aceita apenas as autoridades que a Cloudflare usa para ela: Google Trust Services (raízes R1 a R4 e a GlobalSign que as assina), Let's Encrypt (ISRG X1 e X2) e SSL.com. As raízes vêm do pacote da Mozilla e ficam em `trusted_roots.dart`. Um proxy com certificado próprio, como numa rede corporativa ou num Wi-Fi malicioso, é recusado.

- *Por que autoridades e não o certificado do servidor:* ele é trocado a cada poucos meses, fora do nosso controle, e o app pararia.
- *Risco que resta:* a Cloudflare passar a usar uma autoridade fora da lista. A recusa vira `InsecureConnectionFailure` (sem retentativa, com mensagem própria) e é enviada ao Sentry, então a equipe vê antes de muitos usuários reclamarem. A correção é publicar uma versão com a raiz nova.
- O extrato simulado não usa rede, então não tem pinning.

**Observabilidade.** Sentry, ligado só quando `SENTRY_DSN` existe. Captura erros não tratados do Flutter e da plataforma, e o `ApiClient` reporta o que não deveria acontecer: resposta fora do contrato, erro inesperado e certificado recusado. Falta de rede e 429 são esperados e não são enviados.

Num app financeiro, o padrão do SDK envia demais. Ficaram desligados: captura de tela, árvore de widgets e toques (mostrariam saldo e textos), dados pessoais, requisição (headers com a chave, query com a busca), usuário e nome do aparelho. Breadcrumbs perdem mensagem e dados, exceto a URL sem query. O erro do `ApiClient` leva só caminho, tipo e status.

Com `--obfuscate`, a pilha só fica legível no Sentry depois de enviar `symbols/` com o `sentry-cli`. Isso fica fora do CI, porque exige um token da conta.
