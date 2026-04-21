begin;

alter table deals
add column if not exists team_id bigint references teams(id) on delete restrict;

create table if not exists team_admin_rates (
    id bigserial primary key,
    team_id bigint not null references teams(id) on delete cascade,
    admin_worker_id bigint not null references workers(id) on delete cascade,
    ref_rate numeric(10,4) not null check (ref_rate >= 0),
    is_active boolean not null default true,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint uq_team_admin_rates unique (team_id, admin_worker_id)
);

create table if not exists deal_referral_accruals (
    id bigserial primary key,
    deal_id bigint not null references deals(id) on delete cascade,
    team_id bigint not null references teams(id) on delete restrict,
    executor_worker_id bigint not null references workers(id) on delete restrict,
    admin_worker_id bigint not null references workers(id) on delete restrict,
    applied_ref_rate numeric(10,4) not null check (applied_ref_rate >= 0),
    ref_amount numeric(18,2) not null check (ref_amount >= 0),
    created_at timestamptz not null default now(),
    constraint uq_deal_referral_accruals unique (deal_id, admin_worker_id)
);

create index if not exists idx_team_admin_rates_team_id
    on team_admin_rates(team_id);

create index if not exists idx_team_admin_rates_admin_worker_id
    on team_admin_rates(admin_worker_id);

create index if not exists idx_deal_referral_accruals_deal_id
    on deal_referral_accruals(deal_id);

create index if not exists idx_deal_referral_accruals_admin_worker_id
    on deal_referral_accruals(admin_worker_id);

update deals d
set team_id = w.team_id
from workers w
where w.id = d.worker_id
  and d.team_id is null;

alter table deals
alter column team_id drop not null;

insert into team_admin_rates (team_id, admin_worker_id, ref_rate)
select
    w.team_id,
    w.id,
    t.ref_rate
from workers w
join worker_rights wr
  on wr.worker_id = w.id
 and wr.right_code = 'admin'
join teams t
  on t.id = w.team_id
on conflict (team_id, admin_worker_id) do nothing;

commit;