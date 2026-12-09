-- 1. Создание таблицы
create table sellers (
    id             int primary key,
    name           varchar(100) not null,
    manager_id     int references sellers(id),
    rewards_amount numeric(14, 2) default 0 not null
);

-- Обязательный индекс для быстрого поиска подчиненных по дереву
create index idx_sellers_manager_id on sellers(manager_id);

comment on column sellers.id is 'id пользователя';
comment on column sellers.name is 'Пользователь';
comment on column sellers.manager_id is 'Ссылка на id этой же таблицы - Мастер-пользователь';
comment on column sellers.rewards_amount is 'Размер личного вознаграждения';

-- 2. Тестовые данные
insert into sellers (id, name, manager_id, rewards_amount) values
(1, 'Вася', null, 1000),
(2, 'Петя', 10, 1000),
(3, 'Гена', 4, 1000),
(4, 'Юра', 8, 1000),
(5, 'Кеша', 9, 1000),
(6, 'Саша', 10, 1000),
(7, 'Ваня', 9, 1000),
(8, 'Витя', null, 1000),
(9, 'Вова', 1, 1000),
(10, 'Никита', 1, 1000);

-- 3. Расчет с защитой от зацикливания (PostgreSQL 14+)
with recursive seller_hierarchy as (
    select id as parent_id,
           id as child_id,
           name,
           rewards_amount
      from sellers
    union all
    select sh.parent_id,
           s.id,
           sh.name,
           s.rewards_amount
      from sellers s
      join seller_hierarchy sh on s.manager_id = sh.child_id
) cycle child_id set is_cycle using path
select parent_id,
       name,
       sum(rewards_amount) as total_rewards
  from seller_hierarchy
 where not is_cycle
 group by parent_id, name
 order by parent_id;
