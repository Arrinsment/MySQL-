-- ============================================================
-- 事务（2026-12-16 补全）
-- 大白话：事务 = 把几条SQL捆成一件事，要么全成功，要么全失败回滚
-- 经典例子：转账。A扣钱和B加钱必须同生共死，不能只执行一半
-- 最近学的Spring @Transactional、事务传播，底层靠的就是这里的机制
-- ============================================================

-- ===================== 1. 手动提交三步曲 =====================
-- MySQL默认 autocommit=1：每条SQL执行完自动提交，没法反悔
select @@autocommit; -- 1

-- 第一步：开启事务（两种写法等价）
start transaction;
-- begin;

-- 第二步：执行一组SQL（转账演示：id=1扣1000，id=2加1000）
update emp set salary = salary - 1000 where id = 1;
update emp set salary = salary + 1000 where id = 2;

-- 第三步：没出错 → 提交，改动永久生效
commit;

-- 中途出错 → 回滚，两条update全部作废，回到事务开始前的状态
-- rollback;

-- ===================== 2. ACID 四大特性 =====================
-- A 原子性(Atomicity)  ：捆在一起不可分割，要么全成要么全败（靠undo log实现回滚）
-- C 一致性(Consistency)：事务前后数据守恒，转账前后两人工资总和不变
-- I 隔离性(Isolation)  ：多个事务并发执行互不干扰（靠锁 + MVCC实现）
-- D 持久性(Durability) ：一旦commit，断电重启数据也还在（靠redo log实现）

-- ===================== 3. 并发三大问题 =====================
-- 脏读      ：读到了别人【还没提交】的数据（人家一回滚，你读的就是垃圾）
-- 不可重复读：同一事务里两次读【同一行】，值不一样（别人中途update并提交了）
-- 幻读      ：同一事务里两次【范围查询】，行数不一样（别人中途insert了新行并提交）
-- 区分口诀：脏读=读到未提交；不可重复读=针对update；幻读=针对insert

-- ===================== 4. 四个隔离级别 =====================
-- 从松到严：安全性越来越高，并发性能越来越差
-- | 隔离级别                    | 脏读 | 不可重复读 | 幻读   |
-- | read uncommitted 读未提交   | 可能 | 可能       | 可能   |
-- | read committed   读已提交RC | 不会 | 可能       | 可能   |
-- | repeatable read  可重复读RR | 不会 | 不会       | 基本不会* |
-- | serializable     串行化     | 不会 | 不会       | 不会   |
-- *InnoDB的RR下：快照读(普通select)靠MVCC、当前读(select...for update)靠临键锁，
--  基本把幻读也堵住了，这是MySQL默认级别敢叫RR的底气
-- MySQL默认RR；Oracle/PostgreSQL默认RC；不少互联网公司会把MySQL也调成RC

-- 查当前隔离级别（MySQL 8.0写法，5.7是@@tx_isolation）
select @@transaction_isolation; -- REPEATABLE-READ

-- 设置隔离级别（session只影响当前会话，做实验用；global影响全局）
set session transaction isolation level read uncommitted;
set session transaction isolation level read committed;
set session transaction isolation level repeatable read;
set session transaction isolation level serializable;

-- ===================== 5. 脏读复现实验（开两个DataGrip会话） =====================
-- 会话A：set session transaction isolation level read uncommitted;
-- 会话B：start transaction;
--        update emp set salary = 99999 where id = 1;   -- 故意不commit
-- 会话A：select salary from emp where id = 1;
--        → 读到99999！但B还没提交，这就是脏读
-- 会话B：rollback;   -- A刚才读到的数据等于从来没存在过
--
-- 把会话A改成 read committed 再试一遍：
--        B未提交时A读到旧值，B提交后A才读到新值 → 脏读消失
--
-- 不可重复读实验：A用RC，事务内先select一次；B改值并commit；A再select
--        → 两次值不一样。把A换成RR再试 → 两次值一样（MVCC快照读）

-- ===================== 6. 和Spring事务的关系 =====================
-- @Transactional 底层 = JDBC的 setAutoCommit(false) + commit()/rollback()
-- 传播行为(REQUIRED/REQUIRES_NEW等)是Spring层面的规则：决定"要不要开新事务、
-- 加不加入已有事务"；数据库本身没有传播概念，它只认 begin/commit/rollback
-- 所以@Transactional失效的经典坑（同类内部调用、方法不是public、异常被catch吞掉）
-- 本质都是Spring没机会帮你执行"开启事务"这一步