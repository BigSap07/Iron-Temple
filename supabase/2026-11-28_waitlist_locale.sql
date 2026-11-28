-- Iron Temple waitlist: language the person signed up in (nl, en, fr),
-- so update mails can go out in the right language. Older rows stay null.
alter table public.waitlist
  add column if not exists locale text;

alter table public.waitlist
  drop constraint if exists waitlist_locale_check;
alter table public.waitlist
  add constraint waitlist_locale_check
  check (locale is null or locale in ('nl', 'en', 'fr'));

grant insert (locale) on public.waitlist to anon;
grant select (locale) on public.waitlist to authenticated;

select column_name from information_schema.columns
where table_schema = 'public' and table_name = 'waitlist'
order by ordinal_position;
