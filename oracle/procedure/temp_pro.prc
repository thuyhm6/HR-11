CREATE OR REPLACE PROCEDURE "TEMP_PRO" is
TYPE ref_cursor_type IS REF CURSOR;  --定义一个动态<a target="_blank" style="color: #0000F0; display:inline; position:static; background:none;" href="http://www.so.com/s?q=%E6%B8%B8%E6%A0%87=utf-8=se_lighten_f">游标</a>
tablename varchar2(200) default 'ess_client';
v_sql varchar2(1000);
mobile varchar2(15);
usrs ref_cursor_type;
begin
  --使用<a target="_blank" style="color: #0000F0; display:inline; position:static; background:none;" href="http://www.so.com/s?q=%E8%BF%9E%E6%8E%A5%E7%AC%A6=utf-8=se_lighten_f">连接符</a>拼接成一条完整SQL
  v_sql := 'select usrmsisdn from '||tablename||' where rownum < 11';
  --打开游标
  open usrs for v_sql ;
  loop
      fetch usrs into mobile;
      exit when usrs%notfound;
      --insert into tmp(usrmsisdn) values(mobile);
  end loop;
  close usrs;
  commit;
end;
/

