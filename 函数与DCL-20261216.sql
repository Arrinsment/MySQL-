-- ============================================================
-- 函数 + DCL（2026-12-16 补全）
-- 之前笔记覆盖了 DDL/DML/DQL/多表，函数和DCL一直没整理，这里补上
-- 函数分四类：字符串、数值、日期、流程控制
-- ============================================================

-- ===================== 1. 字符串函数 =====================
-- concat：拼接字符串。大坑：任何一个参数是null，整个结果就是null
select concat('Hello', ' MySQL');             -- Hello MySQL
select concat(name, '-', username) from emp;  -- 姓名-用户名

-- lower / upper：转小写 / 转大写
select lower('Hello'); -- hello
select upper('Hello'); -- HELLO

-- lpad / rpad：左/右填充到指定长度（不够就补字符，超了就截断）
select lpad('01', 5, '-');  -- ---01
select rpad('01', 5, '-');  -- 01---

-- trim：去掉两端空格（中间的去不掉）
select trim('  hello mysql  '); -- hello mysql

-- substring：截取。注意！SQL里下标从1开始，不是0（和Java不一样）
select substring('hello mysql', 1, 5); -- hello

-- replace：替换
select replace('hello mysql', 'mysql', 'java'); -- hello java

-- ===================== 2. 数值函数 =====================
select ceil(1.1);        -- 2    向上取整
select floor(1.9);       -- 1    向下取整
select mod(7, 3);        -- 1    取余
select round(3.1415, 2); -- 3.14 四舍五入保留2位
select rand();           -- 0~1之间的随机数

-- ===================== 3. 日期函数 =====================
select now();      -- 当前日期+时间（datetime）
select curdate();  -- 当前日期
select curtime();  -- 当前时间
select year(now()), month(now()), day(now()); -- 取年/月/日

-- date_add：日期加减（interval 是固定搭配）
select date_add(now(), interval 7 day);    -- 7天后
select date_add(now(), interval -1 month); -- 1个月前

-- datediff：两个日期差几天（前减后，只算日期部分，时分秒忽略）
select datediff('2026-12-16', '2026-12-01'); -- 15

-- date_format：日期转字符串（%Y四位年 %m月 %d日 %H时 %i分 %s秒）
select date_format(now(), '%Y年%m月%d日');

-- 案例：查所有员工的入职天数，按天数倒序
select name, datediff(curdate(), entry_date) as 入职天数
from emp
order by 入职天数 desc;

-- ===================== 4. 流程控制函数 =====================
-- if(条件, 真值, 假值)：二选一
select if(true, 'ok', 'no'); -- ok

-- ifnull(值, 兜底)：不是null就用原值，是null就用兜底值（处理null的神器）
select ifnull(null, '默认'); -- 默认
select name, ifnull(job, '未分配') from emp;

-- nullif(a, b)：相等返回null，不等返回a
select nullif(1, 1); -- null

-- case when：多分支，两种写法
-- 写法一：case 字段 when 值 then ...（只做等值判断）
select name,
       case job when 1 then '班主任' when 2 then '讲师' when 3 then '学工主管'
                when 4 then '教研主管' when 5 then '咨询师' else '未分配' end as 职位
from emp;

-- 写法二：case when 条件 then ...（能做范围判断，更灵活）
select name,
       case when salary >= 10000 then '高薪'
            when salary >= 6000  then '中等'
            else '加油' end as 薪资档
from emp;

-- ===================== 5. DCL 用户与权限 =====================
-- DCL：管理数据库用户、控制访问权限（工作中一般DBA负责，了解即可）
-- 用户标识是 '用户名'@'主机'：localhost只允许本机连，%允许任意主机连

-- 查mysql自带的用户表
select user, host from mysql.user;

-- 创建用户
create user 'itcast'@'localhost' identified by '123456';

-- 修改密码
alter user 'itcast'@'localhost' identified with mysql_native_password by '654321';

-- 授权：把 db01 库所有表的所有权限给 itcast
grant all on db01.* to 'itcast'@'localhost';

-- 查询某用户的权限
show grants for 'itcast'@'localhost';

-- 撤销权限
revoke all on db01.* from 'itcast'@'localhost';

-- 删除用户
drop user 'itcast'@'localhost';