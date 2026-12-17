-- 多表查询
-- 就是通过emp.dept_id和dept.id之间去建立联系
select * from emp ,dept where emp.dept_id=dept.id;

-- ============================= 内连接 ==========================
-- A. 查询所有员工的ID, 姓名 , 及所属的部门名称 (隐式、显式内连接实现)

-- 隐式内连接:(有个笛卡尔积,就会把每个员工的数据和部门的每条数据对应起来,就会导致一个员工有多个部门,显然很多是重复的)
-- 所以,我们就把每个员工的部门id(emp.dept_id)与部门id(dept.id)建立联系,筛选出无效数据,利用id相等去取交集
select emp.id ,emp.name,dept.name from emp,dept where emp.dept_id=dept.id;

-- 显示内连接
-- 和隐式内连接的区别,多张表之间用 inner join(或者不写inner)连接,判断条件不是where 而是 on
select emp.id ,emp.name,dept.name from emp inner join dept on emp.dept_id=dept.id;
select emp.id ,emp.name,dept.name from emp  join dept on emp.dept_id=dept.id;


-- B. 查询 性别为男, 且工资 高于8000 的员工的ID, 姓名, 及所属的部门名称 (隐式、显式内连接实现)

-- 隐式实现
select emp.id ,emp.name,dept.name from emp,dept where emp.dept_id=dept.id and  emp.gender=1 and emp.salary>8000;

-- 显示关系
select emp.id ,emp.name,dept.name from emp join dept on emp.dept_id=dept.id and  emp.gender=1 and emp.salary>8000;


-- 为表去取别名(在表名字的后面去加个 as 然后接着跟上你要去取的别名(emp as e)当然这个as 也是可以去省略的)
select e.id ,e.name,d.name from emp e,dept d where e.dept_id=d.id and  e.gender=1 and e.salary>8000;

-- ========================= 别名as补充(2026-12-17) =========================
-- 复习重点: as 不管列别名还是表别名,都可以省略,直接跟名字就行
-- 表别名: from emp as e 等价于 from emp e (上面其实一直在省略)
-- 列别名: select e.name as masterName 等价于 select e.name masterName

-- 1.列别名: 给查出来的列换个名字,两种写法效果一模一样
select e.name as masterName from emp e;
select e.name masterName from emp e;

-- 2.计算列起别名: case when 算出来的新列,数据库表里本来没有这列,要自己起名
-- 比如班级状态: 当前时间>结课时间→已结课; 当前时间<开课时间→未开班; 否则在读中
select c.*,
       (case when now() > c.end_date then '已结课'
             when now() < c.begin_date then '未开班'
             else '在读中' end) as status
from clazz c;
-- 注意: end 是 case 的结束标记(相当于if-else的闭合括号),as status 才是起别名
-- as 也能省,写成 end) status 一样跑,之前统计职位人数里的 end) pos 就是这种省略写法

-- 3.什么时候建议留着as: case when/函数这种长表达式后面留as,一眼看出"这里开始起别名"
--   短列(e.name masterName)省了无所谓,语法上随便省,可读性上长表达式留着

-- 4.和MyBatis的关系: 别名要和实体类属性名对上,才能自动封装
-- e.name as masterName → 封装进Clazz类的masterName属性; 不起别名的话,name列对不上masterName

-- =============================== 外连接 ============================
-- A. 查询员工表 所有 员工的姓名, 和对应的部门名称 (左外连接)
-- 左外连接是完全包括左表的数据还有左右表的交集 ,要用到 A left outer(可以省略) join B,左表放A的位置,右表放B的位置,后面加上一个 on在加上一个联查条件
-- 这样一个好处就是可以把左表的全部都查到

select  e.name,d.name from emp e left outer join dept d on e.dept_id = d.id;
select  e.name,d.name from emp e left  join dept d on e.dept_id = d.id;


-- B. 查询部门表 所有 部门的名称, 和对应的员工名称 (右外连接)要用到 A right outer(可以省略) join B,左表放A的位置,右表放B的位置,后面加上一个 on在加上一个联查条件
select   e.name,d.name from  emp e right outer join dept d on e.dept_id = d.id;
select   e.name,d.name from  emp e right  join dept d on e.dept_id = d.id;




-- C. 查询工资 高于8000 的 所有员工的姓名, 和对应的部门名称 (左外连接)
select  e.name,d.name from emp e left  join dept d on e.dept_id = d.id where  e.salary>8000;

-- 复习重点(易混): on 和 where 的区别
-- 内连接: 条件放on还是where,结果一样(都是取交集后再筛)
-- 外连接: 不一样!on是"连接时"的条件,不满足也保留左表行(右边补null);
--         where是"连接后"再筛,会把补null的行筛掉 → 左外连接实际变回内连接
-- 所以外连接想保留左表全部,过滤右表的条件要放on,放where就白左外了



-- ========================= 子查询 ================================
-- 标量子查询
-- A. 查询 最早入职 的员工信息
-- 1. 先去获取最早的入职时间
select  min(emp.entry_date)from emp;
-- 2.查询最早入职的员工信息
select  * from  emp where  entry_date='2000-01-01';

-- 3.把这2个合并在一起去
select  * from  emp where  entry_date=(select  min(emp.entry_date)from emp);

-- B. 查询在 "阮小五" 入职之后入职的员工信息

-- 1.查询"阮小五"的入职时间
select emp.entry_date from emp where name='阮小五';
-- 得到的入职日期是'2015-01-01'

-- 2.查询 在该时间 之后的入职的员工信息
select  * from emp where entry_date>'2015-01-01';

-- 3.把1,2的合并在一起
select  * from emp where entry_date>(select emp.entry_date from emp where name='阮小五');

-- 列子查询
-- A. 查询 "教研部" 和 "咨询部" 的所有员工信息

-- 1.先去查询 "教研部" 和 "咨询部" 的部门ID
 select  id from  dept where  name='教研部' or name='咨询部';
-- 2 , 3

-- 2.查询指定ID部门的员工信息
select  * from  emp where  dept_id in (2,3);
select  * from  emp where  dept_id in ( select  id from  dept where  name='教研部' or name='咨询部');

-- 行子查询
-- A. 查询与 "李忠" 的薪资 及 职位都相同的员工信息 ;
-- 1.查询李忠的薪资和职位
   select  emp.salary ,emp.job from emp where name='李忠';
-- 5000 5

-- 2.查询指定薪资和职位的员工信息
select * from  emp where  salary=5000 and  job = 5;

-- 3.就是把上面和下面的给合并在一起
    select * from  emp where  salary=(select  emp.salary  from emp where name='李忠') and  job = ( select  emp.job from emp where name='李忠');

-- 补充: 上面其实是"两个标量子查询"的写法,真正的行子查询长这样(一次查一行多列):
select * from emp where (salary, job) = (select salary, job from emp where name = '李忠');
-- 左边括号里几个字段,右边子查询就要查几个字段,顺序一一对应


-- 表子查询
-- A. 获取每个部门中薪资最高的员工信息

-- 1.先去获取每个部门的最高薪资------
select  dept_id , max(salary) from  emp group by  dept_id;
-- 上面查询的结果实际上我们也可以把他去看作是一个新的表,然后根据这张表我们又去查询

select  * from  emp e,(select  dept_id , max(salary) max_sal from  emp group by  dept_id) a where e.dept_id=a.dept_id and  e.salary=a.max_sal;


-- 需求:
-- 1. 查询 "教研部" 性别为 男，且在 "2011-05-01" 之后入职的员工信息 。

select * from emp where  emp.dept_id=(select  id from  dept where  name='教研部' ) and gender=1 and  entry_date >'2011-05-01';


-- 这里还有一种实现方式,就是利用内连接,直接将2张表去建立联系,这种方法现在来看确实直接,不用动脑,模拟题目的要求
select  emp.* from  emp,dept where  emp.dept_id=dept.id and  dept.name='教研部'and  emp.gender=1 and emp.entry_date>'2011-05-01';



-- 2. 查询工资 低于公司平均工资的 且 性别为男 的员工信息 。

-- 这里要去查询平均薪资要去用到 一个函数叫 avg
    select  avg(emp.salary) from  emp;
-- 修正(2026-12-16): 题目是"低于",原来写成>了,应为<
    select * from emp where  emp.salary<(select  avg(emp.salary) from emp) and gender=1;


-- 3. 查询部门人数超过 10 人的部门名称 。

--  员工表和部门表
-- 过滤表里面原本就存在的字段：where
-- 过滤分组统计之后算出来的值：having
-- select字段后面不能随便去书写  能写的一般是 分组字段+聚合函数
select d.name, count(d.name) from  emp e,dept d where e.dept_id=d.id group by d.name  having count(d.name)>10;



-- 4. 查询在 "2010-05-01" 后入职，且薪资高于 10000 的 "教研部" 员工信息，并根据薪资倒序排序。
-- SQL 关键字固定顺序： `SELECT ... FROM ... WHERE ... ORDER BY ...`

    select * from emp  where (salary>10000 and entry_date>'2010-05-01' and emp.dept_id=(select dept.id from dept where name='教研部')) order by emp.salary desc;


-- 5. 查询工资 低于本部门平均工资的员工信息
-- 1.先去查每个部门的平均工资,然后在把他们看作是一个新的表

 select d.name ,avg(e.salary) avg_s from emp e ,dept d where e.dept_id=d.id group by d.name;

 -- 2.接下来把上面的看作是一个新的表,在去计算平均值

 select * from emp e,( select d.name ,avg(e.salary) avg_s  from emp e ,dept d where e.dept_id=d.id group by d.name)  a where  e.salary < a.avg_s;

-- 复习重点: 上面这条有两个坑(详见 多表查询知识点整理-20261209.md)
-- 坑1: 只比了工资没关联部门 → 变成"低于任意部门的平均工资",逻辑错
-- 坑2: 用name关联不如用id,name可能重名
-- 修正版: 子查询里带出部门id,外面用dept_id关联
select e.*
from emp e, (
    select d.id dept_id, avg(e.salary) avg_s
    from emp e, dept d
    where e.dept_id = d.id
    group by d.id
) a
where e.dept_id = a.dept_id
  and e.salary < a.avg_s;








