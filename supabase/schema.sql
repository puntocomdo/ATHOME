-- Run this once in Supabase: SQL Editor -> New query -> paste -> Run.
create table if not exists accounts (
  id text primary key,          -- request code, like AB12-CD34
  parent text, contact text, child text,
  grade int, school text,      -- grade 0 = PF
  status text default 'pending', -- pending | approved | rejected
  created bigint, approved bigint, exp bigint,
  reason text,
  username text unique,
  token text,
  start text not null default ''  -- first week the child still has to do, like 2-3 (earlier weeks were covered in class)
);
alter table accounts add column if not exists start text not null default '';
create table if not exists progress (
  username text primary key,
  grade int, school text,
  data jsonb,
  updated bigint
);
-- Nobody can read these tables from the browser. Only your server, using the service key, can.
alter table accounts enable row level security;
alter table progress enable row level security;

-- Words (edited from the admin "Words" page). Already created in your project.
create table if not exists words (
  id bigint generated always as identity primary key,
  lang text not null default 'en',
  grade int not null,
  unit int not null default 1,
  week int not null default 1,
  school text not null default '',      -- blank = every school
  word text not null,
  definition text not null default '',
  sentence text not null default '',
  photo text not null default '',       -- file name in public/photos, or a full web address
  sight boolean not null default false, -- true = no photo, show the sentence with a blank
  active boolean not null default true,
  updated bigint
);
create unique index if not exists words_unique on words (lang, grade, unit, week, word, school);
create index if not exists words_lookup on words (grade, lang);
alter table words enable row level security;

-- Schools that have words (for the school filter on the Words page). Already created in your project.
create or replace view word_schools with (security_invoker = true) as select school, count(*)::int as n from words group by school;
revoke all on word_schools from anon, authenticated;

-- Payment by bank transfer (Oct/Nov 2026). Already created in your project.
create table if not exists settings (key text primary key, value jsonb not null default '{}'::jsonb, updated bigint); -- key 'pay' = bank details shown at sign-up
alter table settings enable row level security;
alter table accounts add column if not exists receipt text not null default '';  -- file name in the PRIVATE storage bucket "receipts"
alter table accounts add column if not exists receipt_at bigint;
-- storage bucket "receipts": private, 5 MB max, jpg/png/webp/pdf. Only the admin page gets a 10-minute link to view a receipt.
