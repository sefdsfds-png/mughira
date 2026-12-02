-- منصة متوسطة المغيرة بن شعبة: تهيئة قاعدة البيانات (تُشغَّل مرة واحدة في SQL Editor)
create table if not exists public.docs(
  path text primary key,
  coll text not null,
  data jsonb not null,
  updated_at timestamptz not null default now()
);
alter table public.docs enable row level security;
drop policy if exists "docs read all" on public.docs;
drop policy if exists "docs teacher insert" on public.docs;
drop policy if exists "docs teacher update" on public.docs;
drop policy if exists "docs teacher delete" on public.docs;
create policy "docs read all" on public.docs for select to anon, authenticated using (true);
create policy "docs teacher insert" on public.docs for insert to authenticated with check (true);
create policy "docs teacher update" on public.docs for update to authenticated using (true) with check (true);
create policy "docs teacher delete" on public.docs for delete to authenticated using (true);
alter table public.docs replica identity full;
do $$ begin
  alter publication supabase_realtime add table public.docs;
exception when duplicate_object then null; end $$;

insert into storage.buckets(id,name,public,file_size_limit)
values('files','files',false,52428800) on conflict (id) do nothing;
drop policy if exists "files read all" on storage.objects;
drop policy if exists "files teacher write" on storage.objects;
drop policy if exists "files teacher delete" on storage.objects;
create policy "files read all" on storage.objects for select to anon, authenticated using (bucket_id='files');
create policy "files teacher write" on storage.objects for insert to authenticated with check (bucket_id='files');
create policy "files teacher delete" on storage.objects for delete to authenticated using (bucket_id='files');
