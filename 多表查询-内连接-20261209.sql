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


