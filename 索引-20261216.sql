-- ============================================================
-- 索引（2026-12-16 补全）
-- 大白话：索引 = 书的目录。没目录找内容要一页页翻（全表扫描），
-- 有目录直接翻到对应页。代价：目录本身占空间，改书时目录也要跟着改
-- ============================================================

-- ===================== 1. 基本操作 =====================
-- 建普通索引（命名习惯：idx_表名_字段名）
create index idx_emp_name on emp(name);

-- 建唯一索引（值不能重复；unique约束底层就是唯一索引）
create unique index idx_emp_phone on emp(phone);

-- 建联合索引（一个索引管多个字段，字段顺序很重要！）
create index idx_emp_job_salary on emp(job, salary);

-- 查看表上所有索引
show index from emp;

-- 删除索引
drop index idx_emp_name on emp;

-- ===================== 2. explain 看执行计划 =====================
-- 在select前加explain，看MySQL打算怎么查（不真正执行）
explain select * from emp where name = '宋江';
-- 重点看三列：
-- type：访问类型，好→差大致是 system>const>eq_ref>ref>range>index>ALL
--       ALL=全表扫描(没走索引)；range=范围扫描；ref=普通索引等值匹配
-- key ：实际用到的索引名，NULL就是没走索引
-- rows：预估要扫多少行，越少越好
-- Extra：Using index=覆盖索引(好)；Using filesort=额外排序(要优化)

-- ===================== 3. 最左前缀法则（联合索引核心） =====================
-- 联合索引 idx_emp_job_salary(job, salary)：先按job排，job相同再按salary排
-- 走索引：where job = 2                   （用到job）
-- 走索引：where job = 2 and salary > 8000 （job+salary全用上）
-- 走索引：where salary > 8000 and job = 2 （优化器自动调顺序，和写的顺序无关）
-- 不走  ：where salary > 8000             （跳过了最左的job，索引废了）
-- 截断  ：where job > 2 and salary = 8000 （job用了范围，后面的salary用不上索引）
explain select * from emp where job = 2 and salary > 8000;
explain select * from emp where salary > 8000;

-- ===================== 4. 索引失效常见场景 =====================
-- ① 对索引列做函数/运算：索引目录里存的是原值，算完的值目录里没有
explain select * from emp where substring(name, 1, 1) = '宋'; -- 失效
explain select * from emp where name like '宋%';              -- 改这样才走索引

-- ② like以%开头：目录是按开头排序的，'%江'没法用目录
explain select * from emp where name like '%江'; -- 失效

-- ③ 字符串字段不加引号 → 隐式类型转换，等于对列偷偷做了函数
explain select * from emp where phone = 13309090002;   -- 失效！phone是char类型
explain select * from emp where phone = '13309090002'; -- 加引号才走索引

-- ④ or 两边有一边没索引 → 整体放弃索引
-- ⑤ 优化器算账：要查的数据占全表大半时，走索引反而更慢，直接全表扫（不是bug）

-- ===================== 5. 回表与覆盖索引 =====================
-- InnoDB里：主键索引(聚簇索引)叶子节点存【整行数据】
--           二级索引(普通索引)叶子节点只存【主键值】
-- 用name索引查到主键id → 再拿id去主键索引取整行 = 回表（查了两棵树）
-- 覆盖索引：要查的字段索引里全都有，不用回表
explain select id, name from emp where name = '宋江';
-- id和name都在idx_emp_name里 → 覆盖索引，Extra显示Using index
explain select * from emp where name = '宋江';
-- select * 必然回表 → 这是"少用select *"的又一个理由

-- ===================== 6. 前缀索引（长字符串省空间） =====================
-- 只取字段前N个字符建索引，区分度够用就行（比如头像url、邮箱）
create index idx_emp_image on emp(image(10));

-- ===================== 7. 建索引的原则 =====================
-- 适合建：where / order by / group by / join关联 的字段、区分度高的字段
-- 不适合：数据量小的表、频繁增删改的字段、区分度低的字段(如性别)
-- 索引不是越多越好：每个索引都是一棵B+树，占空间，增删改都要维护它