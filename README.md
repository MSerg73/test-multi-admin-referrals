# Multi Admin Referrals Test

Тестовое задание на доработку логики команд, администраторов и реферальных начислений.

## Что реализовано

- один `worker` может состоять только в одной `team`
- в одной `team` может быть несколько `admin`
- у каждого `admin` своя реферальная ставка
- `workerAmount` начисляется исполнителю сделки
- `refAmount` сделки хранит сумму всех реферальных начислений по сделке
- по каждому `admin` создается отдельная детализация начисления
- по каждому начислению создаются записи в `balance_changes`
- если в команде нет `admin`, то `refAmount = 0`

## Структура

```text
migrations/
  001_init.sql
  002_multi_admin_referrals.sql

sql/
  trigger_func.sql
  seeds.sql
  test_cases.sql