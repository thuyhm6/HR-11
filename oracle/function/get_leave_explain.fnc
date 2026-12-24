create or replace function GET_LEAVE_EXPLAIN(IN_ITEM_NO VARCHAR2,IN_CPNY_ID VARCHAR2) return VARCHAR2 is
  VAR_LEAVE_EXPLAIN VARCHAR2(200);
  
  /**获取休假说明**/
begin
  IF IN_ITEM_NO = '26' THEN 
    VAR_LEAVE_EXPLAIN:='公司实行带薪年休假制度，连续工作满12个月以上的员工可享受带薪休假。';
  ELSIF IN_ITEM_NO = '80000108'THEN
    VAR_LEAVE_EXPLAIN:='集中休假，如申请每天一小时请选择“哺乳假”';
  ELSIF IN_ITEM_NO = '16415'THEN
    VAR_LEAVE_EXPLAIN:='哺乳假，如申请集中休假请选择“哺乳假(集中)”';
  ELSE 
    VAR_LEAVE_EXPLAIN:='公司实行带薪年休假制度，连续工作满12个月以上的员工可享受带薪休假。';
  END IF;
  return  VAR_LEAVE_EXPLAIN;
end GET_LEAVE_EXPLAIN;
/

