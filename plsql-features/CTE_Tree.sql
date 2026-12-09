create table sellers (
    id 			   int primary key,				 -- id пользователя
    name 		   varchar(100),				 -- Пользователь
    manager_id 	   int references sellers(id),   -- Ссылка на id этой же таблицы - Мастрер пользователь
    rewards_amount int                           -- Размер вознаграждения
);

comment on column sellers.id is 'id пользователя';
comment on column sellers.name is 'Пользователь';
comment on column sellers.manager_id is 'Ссылка на id этой же таблицы - Мастрер пользователь';
comment on column sellers.rewards_amount is 'Размер вознаграждения';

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

-----------------------------------------------------------------------------
-- Просмотр данных
-----------------------------------------------------------------------------
select s.id, s.name, m.name as manager , s.rewards_amount 
  from sellers s left join sellers m on s.manager_id = m.id;
-----------------------------------------------------------------------------
-- Общую сумму полученного вознаграждения.
-----------------------------------------------------------------------------
select sum(rewards_amount) as total_company_rewards
  from sellers;
-----------------------------------------------------------------------------
-- Общую сумму полученного вознаграждения по каждому из пользователей 
-- с учётом дочерних узлов, например 
-- сумма вознаграждения Вити = 1000 (Витя) + 1000 (Юра) + 1000 (Гена).
-----------------------------------------------------------------------------
with recursive seller_hierarchy as (
    -- Базовый случай: начинаем с каждого пользователя.
    -- Это начальный уровень иерархии
    -- parent_id - это id самого пользователя как мастрер пользователя
    -- child_id - предпологаемые дочерние узлы
    select id as parent_id,
           id as child_id,
           name,
           rewards_amount
     from sellers
    union all
    -- Рекурсивный шаг: находим все дочерние узлы (прямые и косвенные)
    -- и связываем их с соответствующим мастрер пользователем верхнего уровня.
    select sh.parent_id,
           s.id,
           sh.name,
           s.rewards_amount
    from sellers s join seller_hierarchy sh 
                     on s.manager_id = sh.child_id
)
select sh.parent_id,
       sh.name,
       sum(sh.rewards_amount) as total_rewards
  from seller_hierarchy sh 
 group by sh.parent_id, sh.name
 order by sh.parent_id;

--------------------------
--                             Вася
--             Вова                           Нкикита
--          Кеша    Ваня                    Петя     Саша


-- Также прошу продумать и предложить варианты каким образом можно оптимизировать расчёт, 
-- если будет не 10 пользователей, а 3000000 пользователей.

-- Материализованные представления (Materialized Views), если:
-- Данные обновляются не слишком часто (например, раз в день или в несколько часов).
-- Запросы на чтение выполняются очень часто.
