-- Iron Temple waitlist: signups go through one function.
-- New address: inserted. Existing address without a first name (first list):
-- first name, language and source are filled in. Existing address with a name:
-- left untouched, returns 'exists'. Nobody can overwrite someone else's name.

create or replace function public.join_waitlist(
  p_email text, p_first_name text, p_locale text, p_source text
) returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  v_email text := lower(btrim(p_email));
  v_name  text := btrim(p_first_name);
  v_existing_name text;
  v_found boolean;
begin
  if v_email is null or v_email !~ '^[^\s@]+@[^\s@]+\.[^\s@]{2,}$' or char_length(v_email) > 254 then
    raise exception 'invalid email';
  end if;
  if v_name is null or char_length(v_name) not between 1 and 50 then
    raise exception 'invalid first name';
  end if;
  if p_locale is not null and p_locale not in ('nl', 'en', 'fr') then
    raise exception 'invalid locale';
  end if;
  if p_source is null or char_length(p_source) > 60 then
    raise exception 'invalid source';
  end if;

  select true, first_name into v_found, v_existing_name
  from waitlist where email = v_email;

  if v_found is null then
    insert into waitlist (email, first_name, locale, source)
    values (v_email, v_name, p_locale, p_source);
    return 'created';
  elsif v_existing_name is null then
    update waitlist
    set first_name = v_name, locale = p_locale, source = p_source
    where email = v_email;
    return 'updated';
  else
    return 'exists';
  end if;
end;
$$;

revoke all on function public.join_waitlist(text, text, text, text) from public;
grant execute on function public.join_waitlist(text, text, text, text) to anon;

-- Test (should return 'exists' for an address that already has a name):
-- select public.join_waitlist('carlo@houseofsupps.nl', 'X', 'nl', 'test');
