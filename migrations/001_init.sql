begin;

create table if not exists teams (
    id bigserial primary key,
    name text not null unique,
    ref_rate numeric(10,4) not null default 0 check (ref_rate >= 0),
    created_at timestamptz not null default now()
);

create table if not exists workers (
    id bigserial primary key,
    team_id bigint not null references teams(id) on delete restrict,
    name text not null,
    balance numeric(18,2) not null default 0 check (balance >= 0),
    created_at timestamptz not null default now()
);

create table if not exists worker_rights (
    id bigserial primary key,
    worker_id bigint not null references workers(id) on delete cascade,
    right_code text not null check (right_code in ('admin', 'user')),
    created_at timestamptz not null default now(),
    constraint uq_worker_rights unique (worker_id, right_code)
);

create table if not exists deals (
    id bigserial primary key,
    worker_id bigint not null references workers(id) on delete restrict,
    amount numeric(18,2) not null check (amount >= 0),
    status text not null check (status in ('new', 'success', 'failed')),
    worker_amount numeric(18,2) not null default 0 check (worker_amount >= 0),
    ref_amount numeric(18,2) not null default 0 check (ref_amount >= 0),
    created_at timestamptz not null default now(),
    processed_at timestamptz null
);

create table if not exists balance_changes (
    id bigserial primary key,
    worker_id bigint not null references workers(id) on delete restrict,
    deal_id bigint null references deals(id) on delete set null,
    change_type text not null check (change_type in ('worker_amount', 'ref_amount')),
    amount numeric(18,2) not null check (amount >= 0),
    created_at timestamptz not null default now()
);

create index if not exists idx_workers_team_id
    on workers(team_id);

create index if not exists idx_worker_rights_worker_id
    on worker_rights(worker_id);

create index if not exists idx_deals_worker_id
    on deals(worker_id);

create index if not exists idx_balance_changes_worker_id
    on balance_changes(worker_id);

create index if not exists idx_balance_changes_deal_id
    on balance_changes(deal_id);

commit;