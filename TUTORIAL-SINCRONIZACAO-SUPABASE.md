# Sincronização do Jornada CRM Hub entre PC e celular (Supabase)

Guia para quem **não programa**. Tempo estimado de configuração: 10 a 15 minutos.
Você faz a parte da nuvem **uma vez**; depois só entra com e-mail e senha em cada aparelho.

Arquivos que acompanham este tutorial:

- `Hub.html` — Hub atualizado, com o botão **☁ Nuvem** no topo.
- `index.html` — abre o endereço principal do GitHub Pages e leva para o `Hub.html`.
- `supabase-schema.sql` — script SQL para colar no Supabase (o mesmo código também está abaixo).

---

## 1. Como a solução funciona (e por que Supabase)

O Hub foi feito para funcionar sozinho no navegador, salvando tudo no `localStorage` (o armazenamento local do navegador). Isso continua igual. O que mudou é uma camada **opcional** de sincronização:

- **Supabase** é a nuvem escolhida: um banco de dados gratuito com login protegido. Você não precisa deixar o PC ligado.
- O botão **☁ Nuvem** aparece no topo do Hub. Sem configurar, o Hub continua funcionando 100% local, como antes.
- Ao conectar, o Hub envia seus dados para uma tabela privada no **seu** projeto Supabase e baixa o que estiver lá nos outros aparelhos conectados à mesma conta.
- Cada aparelho mantém uma cópia local. **Sem internet, o Hub continua funcionando**; quando a conexão volta, ele envia o que mudou.

O que a sincronização **não** faz:

- Não é edição simultânea em tempo real. A troca acontece poucos segundos depois de cada alteração e ao voltar para o Hub.
- Não junta automaticamente duas versões diferentes. Se o PC e o celular mudaram coisas diferentes antes de sincronizar, o Hub mostra um aviso de **Conflito** e pergunta qual versão deve valer (veja a seção 8).
- Não substitui o backup em JSON. Continue exportando backup de vez em quando.
- Não sincroniza o código do app, nem favoritos, nem senhas do navegador. Só os dados do CRM/rotina. O código é atualizado pelo GitHub Pages: abra sempre o endereço fixo <https://wesleymoura95.github.io/Journey_HUB/> com internet para carregar a versão publicada mais recente.

**Plano gratuito do Supabase:** dá para ter 2 projetos gratuitos. Um projeto gratuito pode ser pausado se ficar mais de uma semana sem atividade; ele não é apagado e dá para reativar no painel (veja a seção 11).

---

## 2. O que você vai precisar

- Uma conta gratuita no Supabase: <https://supabase.com/dashboard>.
- Um e-mail que você acessa e uma **senha forte** para ser a senha do Hub na nuvem. Ela é diferente da senha do banco de dados do Supabase.
- Abrir o `Hub.html` no mesmo navegador em que seus dados atuais estão salvos (para a primeira conexão enviar tudo que já existe).

---

## 3. Criar o projeto no Supabase

1. Entre em <https://supabase.com/dashboard> (crie a conta se ainda não tiver).
2. Clique em **New project** (Novo projeto).
3. Preencha:
   - **Name:** qualquer nome, por exemplo `jornada-hub`.
   - **Database Password:** clique em gerar e guarde essa senha em um lugar seguro. Ela é a senha técnica do banco; você **não** vai digitá-la no Hub.
   - **Region:** escolha a mais próxima (por exemplo, South America / São Paulo, se aparecer).
   - Plano **Free**.
4. Clique em **Create new project** e espere alguns minutos até o painel do projeto abrir.

Importante: você precisa estar **dentro do projeto** (não na tela geral da conta) para achar o SQL Editor, Authentication e as chaves.

---

## 4. Criar a tabela e as proteções (SQL)

O Hub guarda os dados numa tabela chamada `hub_states`: um único registro por usuário, contendo o estado completo do Hub e um número de revisão.

1. No menu lateral do projeto, clique em **SQL Editor**.
2. Clique em **New query** (Nova consulta).
3. Copie **todo** o conteúdo do arquivo `supabase-schema.sql` e cole na consulta. Se preferir, use o código abaixo.
4. Clique em **Run** (ou Ctrl+Enter). Deve aparecer algo como **Success**.

```sql
-- Jornada CRM Hub - sincronizacao opcional com Supabase
-- Como usar: Supabase Dashboard > SQL Editor > New query > colar tudo > Run.
-- Pode ser executado mais de uma vez sem duplicar a tabela nem as politicas.

create table if not exists public.hub_states (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null check (jsonb_typeof(data) = 'object'),
  revision integer not null default 1 check (revision >= 1),
  updated_at timestamptz not null default now()
);

comment on table public.hub_states is 'Estado completo do Jornada CRM Hub por usuario (sincronizacao opcional).';

-- Row Level Security: cada usuario autenticado so acessa o proprio registro.
alter table public.hub_states enable row level security;

-- Remove acesso do publico anonimo e concede apenas o necessario ao usuario logado.
revoke all on table public.hub_states from anon;
revoke all on table public.hub_states from authenticated;
grant select, insert, update on table public.hub_states to authenticated;

drop policy if exists "hub_states_select_own" on public.hub_states;
create policy "hub_states_select_own"
  on public.hub_states
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "hub_states_insert_own" on public.hub_states;
create policy "hub_states_insert_own"
  on public.hub_states
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "hub_states_update_own" on public.hub_states;
create policy "hub_states_update_own"
  on public.hub_states
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
```

O que esse SQL faz, em palavras simples:

- Cria a tabela `hub_states` com um registro por usuário.
- Liga o **RLS (Row Level Security)**: mesmo que alguém descubra a chave pública do seu projeto, sem estar logado como **você** não consegue ler nem gravar seu registro.
- Dá ao usuário logado permissão apenas de ler, inserir e atualizar o **próprio** registro. Ninguém apaga nada por aqui.

Se der algum erro no SQL, confira se copiou tudo e se está no projeto certo. Você pode rodar o script de novo sem problema.

---

## 5. Criar o seu usuário do Hub

Esse usuário é o "login do Hub". A senha dele **não é salva** no Hub.

1. No menu lateral, abra **Authentication** → **Users**.
2. Clique em **Add user** → **Create new user**.
3. Informe:
   - Seu e-mail.
   - Uma senha forte (use 12 caracteres ou mais; não use a mesma senha do banco).
   - Deixe ligada a opção **Auto Confirm User** (confirmar usuário automaticamente), se aparecer. Assim você já consegue entrar sem clicar em link de confirmação.
4. Clique em **Create user**.

Recomendado (só você vai usar): desligue o cadastro público para ninguém criar conta sozinho no seu projeto.

- Vá em **Authentication** → **Providers** (ou **Sign In / Up**) → **Email**.
- Desligue **Allow new users to sign up** (permitir novos cadastros).
- Mantenha o provedor **Email** habilitado.
- Não é obrigatório para funcionar: mesmo que essa opção fique ligada, cada conta só enxerga os próprios dados. Desligar é só uma camada extra de tranquilidade.

Guarde o e-mail e a senha que você criou. Se a mensagem "E-mail ainda não confirmado" aparecer no Hub, crie o usuário novamente com **Auto Confirm User** ligado ou confirme o e-mail.

---

## 6. Copiar a URL e a chave publicável do projeto

1. No painel do projeto, abra **Connect** (botão no topo) ou **Settings** → **API Keys**. O caminho **Settings → API Keys** mostra todas as chaves.
2. Copie:
   - **Project URL**: algo como `https://abcdefghijklmno.supabase.co`.
   - **Publishable key**: começa com `sb_publishable_...`.
3. Se o seu projeto for antigo e mostrar apenas chaves legadas, use a chave **`anon`** (a que começa com `eyJ...`). Ela funciona do mesmo jeito para o Hub.

**Nunca** cole no Hub a chave `sb_secret_...`, `service_role` ou a senha do banco. Essas são chaves administrativas e não devem sair do painel. O Hub só precisa da URL, da chave publicável (ou `anon`) e do login que você criou.

---

## 7. Conectar o primeiro aparelho (o que já tem seus dados)

Faça primeiro no aparelho/navegador em que o Hub já está sendo usado (normalmente o PC).

1. Abra o endereço fixo <https://wesleymoura95.github.io/Journey_HUB/> nesse mesmo navegador. Se os seus dados antigos estavam salvos em outro endereço ou arquivo, exporte primeiro um backup no Hub antigo, use **Importar backup** no Hub publicado e confira se tudo apareceu antes de continuar. O navegador separa os dados por endereço, então o Hub publicado começa com um espaço local próprio.
2. No topo, clique em **☁ Nuvem**.
3. Preencha:
   - **URL do projeto:** a URL copiada no passo 6.
   - **Chave publicável (publishable/anon):** a chave copiada no passo 6.
   - **E-mail da sua conta no Hub:** o e-mail do passo 5.
   - **Senha:** a senha do passo 5.
4. Clique em **Entrar e sincronizar**.

O que deve acontecer:

- O botão do topo muda para **☁ Em dia** (verde).
- A janela passa a mostrar **Nuvem conectada**, com o e-mail, o status e a data/hora da última sincronização.
- Como a nuvem ainda está vazia, o Hub envia seus dados atuais e cria a **revisão 1** do seu registro. Nada do que já existia é perdido.
- A senha não fica guardada. O navegador guarda só a configuração (URL, chave, e-mail) e um token de sessão renovável para não pedir senha toda hora.

Feche a janela e use o Hub normalmente. Cada alteração é enviada sozinha em menos de 1 segundo quando há internet.

> Dica: se o seu navegador bloqueou algo ou a mensagem citar tabela/permissão, rode o SQL do passo 4 novamente e confira a chave copiada.

---

## 8. Conectar o celular

1. No celular, abra o mesmo endereço fixo <https://wesleymoura95.github.io/Journey_HUB/> no navegador (Chrome, Edge ou Safari). Use sempre o mesmo navegador no celular e evite aba anônima/privada (nesse modo os dados somem ao fechar).
2. Toque em **☁ Nuvem**.
3. Informe a **mesma URL**, a **mesma chave publicável** e o **mesmo e-mail e senha** do passo 5.
4. Toque em **Entrar e sincronizar**.

O que acontece com um celular "novo":

- Se o celular ainda não tinha dados seus, o Hub baixa a versão da nuvem e o botão fica **☁ Em dia**. Pronto: checklist, tarefas, hábitos, CRM, agenda, recompensas etc. ficam iguais aos do PC.

E se o celular **já tinha dados próprios** (você usou o Hub offline nele antes de conectar)?

- O Hub **não sobrescreve nada sozinho**. Aparece a janela **Conflito de sincronização**, com as duas versões e as opções:
  - **Usar dados da nuvem:** mantém a versão que está na nuvem (a do PC) e substitui os dados locais do celular. Use esta se o celular era só um teste ou se os dados do PC são os corretos.
  - **Manter este aparelho:** envia os dados do celular para a nuvem, substituindo a versão do PC. Use se os dados do celular são os que você quer manter.
  - **Baixar backup local:** baixa um arquivo JSON com a versão do celular antes de decidir.
- Não existe "juntar os dois" automaticamente. Se quiser preservar algo dos dois lados, baixe o backup antes e depois importe/ajuste manualmente no lado escolhido.

Depois de conectado, o celular envia e recebe sozinho. Você pode usar os dois aparelhos no mesmo dia normalmente.

---

## 9. O dia a dia e os estados do botão

O botão **☁ ...** no topo mostra o que está acontecendo:

| Botão | O que significa |
|---|---|
| **☁ Nuvem** | Nuvem desligada/não configurada. Tudo funciona localmente. Clique para conectar. |
| **☁ …** | Sincronizando agora (enviando ou buscando). |
| **☁ Em dia** (verde) | Nuvem conectada e sem alterações pendentes. |
| **☁ Pendente** (amarelo) | Você alterou algo e o envio vai começar em instantes. |
| **☁ Offline** (cinza) | Sem internet. Pode continuar usando: tudo fica salvo no aparelho e será enviado quando a conexão voltar. |
| **☁ Erro** (vermelho) | A nuvem não respondeu ou recusou algo. Seus dados continuam salvos no aparelho. Abra a janela para ver a mensagem; o Hub tenta de novo sozinho em alguns segundos. |
| **☁ Conflito** (vermelho) | O aparelho e a nuvem mudaram desde a última sincronização. Abra e escolha qual versão manter. |

Quando a sincronização acontece sozinha:

- **Envio:** cerca de 0,7 segundo depois de cada alteração no Hub.
- **Busca:** ao abrir o Hub, ao voltar para a aba/janela do Hub, ao tocar no botão de voltar para o app, e a cada 20 segundos enquanto o Hub está parado e visível. Se você estiver digitando ou com uma janela do Hub aberta, ele espera você terminar para não atrapalhar.
- **Ao recuperar a internet:** reenvia o que estava pendente e busca novidades.
- **Botão Sincronizar agora:** força uma verificação na hora. Se houver conflito, ele mostra as opções.

Usando na prática:

- **PC e celular com internet:** edite no celular; em segundos o PC recebe ao voltar para o Hub (ou no próximo ciclo automático). Edite no PC; o celular recebe do mesmo jeito.
- **Só um aparelho alterou algo:** a troca é automática e tranquila, mesmo que o outro aparelho tenha ficado fechado.
- **Os dois alteraram coisas diferentes antes de sincronizar:** aparece o conflito (veja abaixo).
- **Sair da nuvem:** na janela **Nuvem conectada**, o botão **Sair da nuvem** desconecta aquele aparelho e apaga só a sessão/token dele. Os dados locais continuam. Se depois você editar desconectado e entrar de novo com a mesma conta, o Hub envia essas edições; se a nuvem não mudou no meio, é automático. Se os dois lados mudaram, ele mostra conflito em vez de perder algo.

---

## 10. Segurança, privacidade e backups

- **Sua senha do Hub não é gravada** no navegador nem enviada para ninguém além do Supabase. O que fica salvo é a sessão (token de acesso e renovação) para você não digitar a senha a cada uso.
- **Chave publicável/anon:** pode ficar no navegador. Ela só identifica o projeto; sem login, ninguém acessa a tabela. **Nunca** use a chave `sb_secret_...` ou `service_role` no Hub.
- **RLS:** o SQL do passo 4 garante que cada usuário autenticado só lê e grava o próprio registro (`user_id = auth.uid()`). O público anônimo não tem permissão na tabela.
- **Aparelho compartilhado:** clique em **Sair da nuvem** ao terminar. Isso apaga a sessão do Hub naquele navegador. Os dados locais do Hub continuam lá; se quiser apagá-los também, limpe os dados do site no navegador (ou use o próprio Hub para apagar) antes de sair. Sair da conta do Supabase no site também é recomendado.
- **Onde os dados ficam:** cópia local no `localStorage` do navegador + cópia na nuvem (Supabase). Limpar os dados do navegador apaga a cópia local e a configuração da nuvem; a nuvem continua com a última versão sincronizada e você pode baixá-la entrando de novo.
- **Backup:** continue usando **Exportar backup local** (na janela da nuvem) ou a exportação que o Hub já tinha de vez em quando. Se precisar restaurar um backup no Hub, importe-o e confira a sincronização em seguida; se outro aparelho tiver alterações mais novas, pode aparecer conflito.
- **Privacidade:** o projeto Supabase é seu. Para uso real, use o endereço HTTPS do GitHub Pages <https://wesleymoura95.github.io/Journey_HUB/>. Ele também funciona aberto como arquivo local, mas cada endereço guarda uma cópia local separada. Não abra o Hub por HTTP em rede pública.

---

## 11. Problemas comuns

| Sintoma | Causa provável | O que fazer |
|---|---|---|
| "URL inválida" | URL incompleta, com espaço ou sem `https://` | Copie de novo o **Project URL** e cole sem espaços. |
| "E-mail ou senha incorretos" | Senha do banco em vez da senha do usuário, ou e-mail errado | Use o e-mail/senha criados em **Authentication → Users**. Se esqueceu, crie outra senha para esse usuário no painel. |
| "E-mail ainda não confirmado" | O usuário foi criado sem confirmar | No painel, confirme o usuário ou crie de novo com **Auto Confirm User** ligado. |
| "Tabela hub_states não encontrada" | SQL não foi executado, ou foi executado em outro projeto | Confira o projeto e rode o SQL do passo 4 de novo. |
| "A nuvem recusou a operação" / permissão (código 403 ou 42501) | Permissões/RLS incompletas | Rode o `supabase-schema.sql` inteiro novamente no projeto certo; confira se colou a chave do mesmo projeto. |
| "Sessão expirada. Entre novamente." | Token expirou ou foi revogado | Clique em **☁ Nuvem** e entre de novo com e-mail e senha. Nenhum dado local se perde. |
| Botão **☁ Erro** com "Sem conexão com a nuvem" | Internet caiu ou URL errada | Verifique a internet. O Hub tenta de novo sozinho e envia quando voltar. |
| Botão **☁ Conflito** | Os dois lados mudaram desde a última sincronização | Abra a janela; se quiser, baixe o backup local antes e escolha a versão que deve valer. |
| Depois de dias sem usar, aparece erro de nuvem/indisponível | Projeto gratuito pausado por baixa atividade | Entre em <https://supabase.com/dashboard>, abra o projeto e clique em **Resume project**. Espere ficar ativo e toque em **Sincronizar agora** no Hub. Os dados locais continuam no aparelho. |
| Mudei a senha no Supabase | A sessão antiga deixa de valer | Saia da nuvem no Hub (ou aguarde o aviso de sessão expirada) e entre com a senha nova. |
| Não atualiza no outro aparelho | Sem internet, Hub fechado, ou aparelho com outra conta/configuração | Confira o botão nos dois aparelhos, use o mesmo e-mail nos dois, abra o Hub no outro aparelho e toque em **Sincronizar agora**. |
| Celular não tem mais os dados depois de limpar o navegador | Limpou o `localStorage` local | Abra o `Hub.html`, conecte de novo com a mesma conta e ele baixa a última versão da nuvem. |
| "Conflito" logo no primeiro login do celular | O celular já tinha dados locais próprios | Normal: escolha **Usar dados da nuvem** (para ficar igual ao PC) ou **Manter este aparelho** (para enviar os do celular). Baixe um backup local antes se estiver em dúvida. |

---

## 12. Resumo em uma página

1. Crie um projeto gratuito no Supabase.
2. SQL Editor → cole `supabase-schema.sql` → Run.
3. Authentication → Users → Add user → Create new user (com Auto Confirm User).
4. Opcional: Providers → Email → desligue "Allow new users to sign up".
5. Copie a **Project URL** e a **Publishable key** (ou `anon`).
6. No PC, abra o `Hub.html` com seus dados → **☁ Nuvem** → preencha e **Entrar e sincronizar**.
7. No celular, abra o mesmo `Hub.html` → **☁ Nuvem** → mesma URL, chave, e-mail e senha.
8. Use normalmente. Se aparecer **Conflito**, escolha a versão correta (baixe backup se precisar). Continue fazendo backups de vez em quando.

Documentação oficial usada como referência:

- Chaves de API do Supabase: <https://supabase.com/docs/guides/api/api-keys>
- Segurança de dados / RLS: <https://supabase.com/docs/guides/database/secure-data>
- Pausa de projetos gratuitos: <https://supabase.com/docs/guides/platform/free-project-pausing>
