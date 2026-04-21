begin;

delete from deal_referral_accruals;
delete from balance_changes;
delete from deals;

update workers
set balance = 0;

insert into deals (id, worker_id, amount, status)
values (1001, 1, 1000.00, 'success');

insert into deals (id, worker_id, amount, status)
values (1002, 3, 1000.00, 'success');

insert into deals (id, worker_id, amount, status)
values (1003, 6, 1000.00, 'success');

commit;

-- 1 admin
select
    d.id,
    d.worker_id,
    d.team_id,
    d.amount,
    d.worker_amount,
    d.ref_amount,
    d.status
from deals d
where d.id = 1001;

select
    dra.deal_id,
    dra.admin_worker_id,
    dra.applied_ref_rate,
    dra.ref_amount
from deal_referral_accruals dra
where dra.deal_id = 1001
order by dra.admin_worker_id;

select
    bc.worker_id,
    bc.deal_id,
    bc.change_type,
    bc.amount
from balance_changes bc
where bc.deal_id = 1001
order by bc.worker_id, bc.change_type;

-- несколько admin
select
    d.id,
    d.worker_id,
    d.team_id,
    d.amount,
    d.worker_amount,
    d.ref_amount,
    d.status
from deals d
where d.id = 1002;

select
    dra.deal_id,
    dra.admin_worker_id,
    dra.applied_ref_rate,
    dra.ref_amount
from deal_referral_accruals dra
where dra.deal_id = 1002
order by dra.admin_worker_id;

select
    bc.worker_id,
    bc.deal_id,
    bc.change_type,
    bc.amount
from balance_changes bc
where bc.deal_id = 1002
order by bc.worker_id, bc.change_type;

-- 0 admin
select
    d.id,
    d.worker_id,
    d.team_id,
    d.amount,
    d.worker_amount,
    d.ref_amount,
    d.status
from deals d
where d.id = 1003;

select
    dra.deal_id,
    dra.admin_worker_id,
    dra.applied_ref_rate,
    dra.ref_amount
from deal_referral_accruals dra
where dra.deal_id = 1003
order by dra.admin_worker_id;

select
    bc.worker_id,
    bc.deal_id,
    bc.change_type,
    bc.amount
from balance_changes bc
where bc.deal_id = 1003
order by bc.worker_id, bc.change_type;

-- итоговые балансы
select
    w.id,
    w.name,
    w.balance
from workers w
order by w.id;