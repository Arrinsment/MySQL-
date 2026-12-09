#查询全部部门,根据查询的最后更新时间倒叙排序
select  id, name, create_time, update_time from  dept order by update_time desc