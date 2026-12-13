# Barbearia NK Cortes

App web de agendamento (mobile-first) da Barbearia NK Cortes — Rua 6 de Agosto, 360, Pirassununga - SP.

## Estrutura
- `index.html` — o app inteiro (HTML + CSS + JS, sem build)
- `supabase/schema.sql` — tabelas, regras de segurança (RLS) e dados iniciais do banco

## Rodar localmente
Abra o `index.html` no navegador, ou: `npx serve .`

## Publicar
1. Suba este repositório no GitHub.
2. No Vercel: Add New > Project > importe o repositório (Framework Preset: Other, sem build command).
3. Cada `git push` na branch `main` publica uma nova versão automaticamente.

## Banco de dados (Supabase)
1. Crie o projeto e rode `supabase/schema.sql` no SQL Editor.
2. Desligue "Confirm email" em Authentication > Providers > Email.
3. Crie o usuário do barbeiro e rode a última linha do schema com o e-mail dele.

## Segurança
- NUNCA commite a chave `service_role` do Supabase nem a senha do banco.
- A chave `anon` é pública por natureza e pode ficar no código: quem protege os dados são as regras RLS do schema.
