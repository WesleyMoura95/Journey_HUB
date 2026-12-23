# Jornada Hub

Aplicativo pessoal de CRM e rotina em um único arquivo HTML. Roda no navegador, funciona offline e pode sincronizar os dados entre PC e celular pelo Supabase.

## Abrir o app

- **Link publicado:** <https://wesleymoura95.github.io/Journey_HUB/>
- **Arquivo local:** abra `Hub.html` no navegador. Ele continua funcionando sem internet e sem conta na nuvem.

## O que tem neste repositório

| Arquivo | Para que serve |
|---|---|
| `Hub.html` | Aplicativo completo, com visual, tarefas, CRM e a opção de sincronização. |
| `index.html` | Abre o endereço principal do GitHub Pages e leva para o `Hub.html`. |
| `TUTORIAL-SINCRONIZACAO-SUPABASE.md` | Passo a passo para configurar a nuvem e conectar PC e celular. |
| `supabase-schema.sql` | Script para criar a tabela e as proteções no Supabase. |
| `CHANGELOG.md` | Histórico das versões entregues. |

## XP, recompensas e prêmios

- **Um único XP:** tarefas, hábitos e bônus de lead entram no mesmo histórico. O nível usa 100% do XP ganho.
- **Dificuldade:** Banal (2 XP), Normal (5 XP), Difícil (10 XP) ou Extrema (20 XP). O tempo opcional soma blocos completos de 5 minutos, uma vez por atividade, até 180 minutos. Quantidade multiplica a base por unidade concluída.
- **Carteira:** cada ganho novo separa 70% para recompensas e 30% para o prêmio em foco; sem foco, os 30% ficam em reserva.
- **Preços:** calculados pelo D (média de XP por dia ativo nos últimos 14 dias ativos; começa em 100 até haver 7 dias). O preço fica congelado na criação e só muda pelo botão **Recalcular**. Recompensas e prêmios usam a mesma lista e o mesmo histórico de resgate.
- **Dados antigos:** XP, resgates e histórico anteriores são preservados na primeira abertura. Atividades antigas recebem a dificuldade Normal para revisão. Exportar e importar backup continua funcionando, inclusive backups antigos.

## Onde ficam os dados

- **No aparelho:** o navegador guarda uma cópia local para funcionar offline.
- **Na nuvem:** quando o Supabase está configurado, os dados ficam na tabela privada `hub_states`, protegida por login.
- **Neste repositório:** fica somente o código do aplicativo. Lançamentos, backups e senhas não são salvos aqui.

## Segurança

- Este repositório é público. Nunca envie backups JSON, dados de clientes, senhas ou chaves secretas do Supabase.
- A chave pública do Supabase é usada pelo navegador e fica guardada nele, fora do repositório. As regras de segurança da tabela limitam cada usuário aos próprios dados.
- Nunca coloque a chave `service_role` no Hub, no GitHub ou em conversa.
- A pasta `backups/` e arquivos `crm-jornada-backup-*.json` estão bloqueados pelo `.gitignore`.

## Atualizações e versões

- Cada mudança no código vira uma **versão** no histórico do Git, com data, descrição e possibilidade de voltar atrás.
- Quando o GitHub Pages estiver ativo, a branch `main` será a versão publicada do app.
- Antes de mudanças arriscadas, o responsável deve criar um backup e testar em uma cópia.
- Versão inicial: `v1.0.0`. Versão atual: `v2.0.0`.
