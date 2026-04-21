begin;

truncate table deal_referral_accruals restart identity cascade;
truncate table balance_changes restart identity cascade;
truncate table team_admin_rates restart identity cascade;
truncate table deals restart identity cascade;
truncate table worker_rights restart identity cascade;
truncate table workers restart identity cascade;
truncate table teams restart identity cascade;

insert into teams (id, name, ref_rate) values
    (1, 'Team One Admin', 5.00),
    (2, 'Team Many Admins', 4.00),
    (3, 'Team No Admin', 3.00);

insert into workers (id, team_id, name, balance) values
    (1, 1, 'Executor One', 0),
    (2, 1, 'Admin One', 0),

    (3, 2, 'Executor Many', 0),
    (4, 2, 'Admin Two A', 0),
    (5, 2, 'Admin Two B', 0),

    (6, 3, 'Executor Zero', 0);

insert into worker_rights (worker_id, right_code) values
    (1, 'user'),
    (2, 'admin'),

    (3, 'user'),
    (4, 'admin'),
    (5, 'admin'),

    (6, 'user');

insert into team_admin_rates (team_id, admin_worker_id, ref_rate) values
    (1, 2, 5.00),
    (2, 4, 7.50),
    (2, 5, 12.00);

select setval('teams_id_seq', (select max(id) from teams));
select setval('workers_id_seq', (select max(id) from workers));
select setval('deals_id_seq', 1, false);
select setval('balance_changes_id_seq', 1, false);
select setval('team_admin_rates_id_seq', (select max(id) from team_admin_rates));
select setval('deal_referral_accruals_id_seq', 1, false);

commit;