-- Anthony Trading: jeder sieht nur seine eigenen Daten
create table public.docs (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  col text not null check (col in ('plans','trades','settings')),
  id text not null check (length(id) between 1 and 80),
  data jsonb not null check (octet_length(data::text) < 262144),
  updated_at timestamptz not null default now(),
  primary key (user_id, col, id)
);
alter table public.docs enable row level security;
revoke all on public.docs from anon, public;
grant select, insert, update, delete on public.docs to authenticated;
create policy "eigene lesen" on public.docs for select to authenticated using ((select auth.uid()) = user_id);
create policy "eigene anlegen" on public.docs for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "eigene aendern" on public.docs for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "eigene loeschen" on public.docs for delete to authenticated using ((select auth.uid()) = user_id);
create function public.docs_stamp() returns trigger language plpgsql set search_path = '' as 'begin new.updated_at := clock_timestamp(); return new; end';
create trigger docs_stamp before insert or update on public.docs for each row execute function public.docs_stamp();
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values ('bilder','bilder',false,10485760,array['image/png','image/jpeg','image/webp','image/gif']);
create policy "bilder lesen" on storage.objects for select to authenticated using (bucket_id = 'bilder' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "bilder hochladen" on storage.objects for insert to authenticated with check (bucket_id = 'bilder' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "bilder loeschen" on storage.objects for delete to authenticated using (bucket_id = 'bilder' and (storage.foldername(name))[1] = (select auth.uid())::text);
