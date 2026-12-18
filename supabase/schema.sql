-- =====================================================================
-- Barbearia NK Cortes — banco de dados (Supabase / PostgreSQL)
-- Cole este arquivo inteiro em: Supabase > SQL Editor > New query > Run
-- =====================================================================

-- ---------- Tabelas ----------
create table profiles (                       -- cadastro dos clientes
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null,
  phone text not null unique,                 -- só dígitos, com DDD
  created_at timestamptz default now()
);

create table admins (                         -- quem é barbeiro
  user_id uuid primary key references auth.users(id) on delete cascade
);

create table services (
  id text primary key,
  name text not null,
  price numeric not null default 0,
  sort int default 0
);

create table bookings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  date date not null,
  time text not null,                         -- 'HH:MM'
  name text not null,
  phone text not null default '',
  names text not null,                        -- serviços escolhidos
  total numeric not null default 0,
  status text not null default 'agendado' check (status in ('agendado','concluido','cancelado')),
  manual boolean not null default false,      -- true = marcado pelo barbeiro
  created_at timestamptz default now()
);
-- Impede dois clientes no mesmo horário (mesmo se clicarem juntos)
create unique index one_booking_per_slot on bookings(date, time) where status <> 'cancelado';

create table blocks (                         -- bloqueios do barbeiro
  date date primary key,
  "full" boolean not null default false,
  times text[] not null default '{}'
);

create table settings (key text primary key, value text not null);

create table messages (                       -- chat cliente <-> barbeiro
  id uuid primary key default gen_random_uuid(),
  phone text not null,                        -- identifica a conversa (telefone do cliente)
  from_role text not null check (from_role in ('barber','client')),
  name text,
  text text not null,
  read boolean not null default false,
  created_at timestamptz default now()
);

-- ---------- Funções auxiliares ----------
create function is_admin() returns boolean language sql security definer set search_path = public stable as
$$ select exists (select 1 from admins where user_id = auth.uid()) $$;

create function my_phone() returns text language sql security definer set search_path = public stable as
$$ select phone from profiles where id = auth.uid() $$;

-- Cliente só enxerga QUAIS horários estão ocupados, nunca os dados de outros clientes
create function taken_slots(d_from date, d_to date) returns table(d date, t text)
language sql security definer set search_path = public stable as
$$ select b.date, b.time from bookings b where b.date between d_from and d_to and b.status <> 'cancelado' $$;

create function mark_read() returns void language sql security definer set search_path = public as
$$ update messages set read = true where phone = my_phone() and from_role = 'barber' $$;

-- ---------- Segurança (Row Level Security) ----------
alter table profiles enable row level security;
alter table admins   enable row level security;
alter table services enable row level security;
alter table bookings enable row level security;
alter table blocks   enable row level security;
alter table settings enable row level security;
alter table messages enable row level security;

create policy "perfil: ver o próprio" on profiles for select using (id = auth.uid() or is_admin());
create policy "perfil: criar o próprio" on profiles for insert with check (id = auth.uid());
create policy "perfil: editar o próprio" on profiles for update using (id = auth.uid());

create policy "serviços: todos veem" on services for select using (true);
create policy "serviços: admin" on services for all using (is_admin()) with check (is_admin());

create policy "bloqueios: todos veem" on blocks for select using (true);
create policy "bloqueios: admin" on blocks for all using (is_admin()) with check (is_admin());

create policy "config: todos veem" on settings for select using (true);
create policy "config: admin" on settings for all using (is_admin()) with check (is_admin());

create policy "agend: cliente vê os seus" on bookings for select
  using (user_id = auth.uid() or phone = my_phone() or is_admin());
create policy "agend: cliente cria o seu" on bookings for insert
  with check (user_id = auth.uid() and phone = my_phone() and status = 'agendado' and manual = false);
create policy "agend: admin faz tudo" on bookings for all using (is_admin()) with check (is_admin());

create policy "chat: cliente vê a sua conversa" on messages for select using (phone = my_phone() or is_admin());
create policy "chat: cliente envia" on messages for insert with check (from_role = 'client' and phone = my_phone());
create policy "chat: admin faz tudo" on messages for all using (is_admin()) with check (is_admin());

-- ---------- Dados iniciais ----------
insert into services (id, name, price, sort) values
  ('corte', 'Corte', 30, 1),
  ('barba', 'Barba', 15, 2),
  ('combo', 'Combo Pai e Filho', 50, 3),
  ('sobr',  'Sobrancelha (cortesia)', 0, 4);
insert into settings (key, value) values ('sat_until', '19');

-- Atualizações em tempo real (chat e agenda)
alter publication supabase_realtime add table bookings, messages, blocks;

-- =====================================================================
-- PASSO FINAL (rode DEPOIS de criar seu usuário em Authentication > Users):
-- troque SEU_EMAIL_AQUI pelo e-mail do barbeiro e execute só esta linha:
--
-- insert into admins (user_id) select id from auth.users where email = 'SEU_EMAIL_AQUI';
-- =====================================================================
