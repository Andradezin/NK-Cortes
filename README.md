# Barbearia NK Cortes

App web de agendamento (mobile-first) — Rua 6 de Agosto, 360, Pirassununga - SP.

## Estrutura
- `index.html` — o app (HTML + CSS + JS, sem build)
- `config.js` — URL e chave pública (publishable/anon) do Supabase
- `supabase/schema.sql` — tabelas, regras de segurança (RLS) e dados iniciais
- `vercel.json` — configuração do Vercel

## Como funciona
- Clientes se cadastram/entram com **telefone + senha** (Supabase Auth; por trás usa o e-mail `telefone@nkcortes.app`).
- O barbeiro entra em "Área do barbeiro" com o **e-mail e senha** do usuário criado no Supabase (precisa estar na tabela `admins`).
- Agenda, bloqueios, serviços, financeiro e chat ficam no banco e sincronizam entre aparelhos (tempo real + atualização a cada 20 s).

## Configuração do Supabase (uma vez)
1. Rodar `supabase/schema.sql` no SQL Editor.
2. Authentication > Providers > Email: desligar **Confirm email**.
3. Criar o usuário do barbeiro e inseri-lo na tabela `admins`.
4. Conferir URL e chave em `config.js`.

## Publicar
`git add . && git commit -m "..." && git push` — o Vercel publica sozinho.

## Segurança
- Nunca commite a chave `service_role` nem a senha do banco.
- A chave publishable/anon é pública; os dados são protegidos pelas regras RLS.
- Regras de antecedência mínima (1 h) e horário de funcionamento são validadas no app; conflito de horário é impedido pelo banco.
