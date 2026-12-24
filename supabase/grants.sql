-- Permissões de tabela para usuários logados. A RLS continua limitando o que cada um vê.
-- Já aplicado no projeto. Sem isso, a checagem de administrador falha e o admin cai na área do cliente.
grant select on public.admins to authenticated;
grant select, insert, update, delete on public.clients to authenticated;
grant select, insert, update, delete on public.projects to authenticated;
grant select, insert, update, delete on public.updates to authenticated;
grant select, insert, update, delete on public.samples to authenticated;
grant select, insert, update, delete on public.sample_photos to authenticated;
