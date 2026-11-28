-- Iron Temple waitlist v2: store a first name for personalised update mails.
-- Run once in the SQL editor of project kvnfsoofioqqqsrquqay.
-- Existing rows keep first_name = null (they signed up before the field existed).

alter table public.waitlist
  add column if not exists first_name text;

alter table public.waitlist
  drop constraint if exists waitlist_first_name_len;
alter table public.waitlist
  add constraint waitlist_first_name_len
  check (first_name is null or char_length(btrim(first_name)) between 1 and 50);

-- Harmless if anon already has table-wide insert; needed if inserts were granted per column.
grant insert (first_name) on public.waitlist to anon;
-- Admin page reads first_name through the logged-in session.
grant select (first_name) on public.waitlist to authenticated;

-- Sanity check: should list first_name.
select column_name, data_type
from information_schema.columns
where table_schema = 'public' and table_name = 'waitlist'
order by ordinal_position;
