create or replace function process_deal_trigger()
returns trigger
language plpgsql
as $$
declare
    v_team_id bigint;
    v_worker_amount numeric(18,2) := 0;
    v_admin_amount numeric(18,2) := 0;
    v_admin record;
    v_worker_balance_change_id bigint;
    v_admin_balance_change_id bigint;
begin
    select w.team_id
      into v_team_id
      from workers w
     where w.id = new.worker_id;

    if v_team_id is null then
        raise exception 'Worker % is not assigned to a team', new.worker_id;
    end if;

    if new.status = 'success' then
        v_worker_amount := round(new.amount * 0.10, 2);
    end if;

    update deals
       set team_id = v_team_id,
           worker_amount = v_worker_amount,
           processed_at = case
               when new.status = 'success' and processed_at is null then now()
               else processed_at
           end
     where id = new.id;

    if new.status <> 'success' then
        return new;
    end if;

    if tg_op = 'UPDATE' then
        if coalesce(old.status, '') = 'success' then
            return new;
        end if;
    end if;

    v_worker_balance_change_id := null;

    insert into balance_changes (
        worker_id,
        deal_id,
        change_type,
        amount
    )
    values (
        new.worker_id,
        new.id,
        'worker_amount',
        v_worker_amount
    )
    on conflict do nothing
    returning id into v_worker_balance_change_id;

    if v_worker_balance_change_id is not null then
        update workers
           set balance = balance + v_worker_amount
         where id = new.worker_id;
    end if;

    for v_admin in
        select
            tar.admin_worker_id,
            tar.ref_rate
        from team_admin_rates tar
        join workers aw
          on aw.id = tar.admin_worker_id
         and aw.team_id = tar.team_id
        join worker_rights wr
          on wr.worker_id = tar.admin_worker_id
         and wr.right_code = 'admin'
        where tar.team_id = v_team_id
          and tar.is_active = true
    loop
        v_admin_amount := round(new.amount * v_admin.ref_rate / 100.0, 2);

        insert into deal_referral_accruals (
            deal_id,
            team_id,
            executor_worker_id,
            admin_worker_id,
            applied_ref_rate,
            ref_amount
        )
        values (
            new.id,
            v_team_id,
            new.worker_id,
            v_admin.admin_worker_id,
            v_admin.ref_rate,
            v_admin_amount
        )
        on conflict (deal_id, admin_worker_id) do nothing;

        v_admin_balance_change_id := null;

        insert into balance_changes (
            worker_id,
            deal_id,
            change_type,
            amount
        )
        values (
            v_admin.admin_worker_id,
            new.id,
            'ref_amount',
            v_admin_amount
        )
        on conflict do nothing
        returning id into v_admin_balance_change_id;

        if v_admin_balance_change_id is not null then
            update workers
               set balance = balance + v_admin_amount
             where id = v_admin.admin_worker_id;
        end if;
    end loop;

    update deals
       set ref_amount = coalesce((
           select sum(dra.ref_amount)
             from deal_referral_accruals dra
            where dra.deal_id = new.id
       ), 0)
     where id = new.id;

    return new;
end;
$$;

drop trigger if exists trg_process_deal on deals;

create trigger trg_process_deal
after insert or update of status, amount, worker_id
on deals
for each row
execute function process_deal_trigger();