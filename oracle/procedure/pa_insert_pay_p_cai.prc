CREATE OR REPLACE PROCEDURE "PA_INSERT_PAY_P_CAI" (AS_CPNY   varchar2,AS_MONTH   varchar2,V_JOB_TP_GR    VARCHAR2,
 V_PAY_AREA_NO    IN VARCHAR2
)

is

   cnt number:=0;
  /**
  --把工资行专列  财务专用


   by:wang  qiang

  date : 2014-09-09
  **/

   V_PAY_PAY_HIST  VARCHAR2(30) := 'PA_SUMMARY_' || AS_CPNY;
   STR    VARCHAR2(30000);
 CURSOR PA_MAP_ITEM is
 select ITEM_ID,MAP_CODE,ITEM_NO from
  pa_item_map_v WHERE CPNY_ID=AS_CPNY
  AND ITEM_ID IN (  select   COLUMN_NAME from user_tab_cols where table_name=upper(V_PAY_PAY_HIST))
  ;





begin

     delete from PAY_PAY_HIST t where t.subsd_cd=AS_CPNY AND T.PAYMNT_MON=AS_MONTH;


   FOR FORMULAR_ROW IN  PA_MAP_ITEM LOOP

      IF  AS_CPNY='LGECH' THEN
       STR :=  'INSERT INTO PAY_PAY_HIST (ITEM_NO,SUBSD_CD,EMPNO,PAYMNT_MON,JOB_TP,PAY_AREA_CD,GR_CD,PAY_CD,PAYMNT_AMT,REMK,RGST_DTIME,UPDT_DTIME,UPDT_USER,USE_YN,PAY_AREA_NO) SELECT  /*+ordered */ '||FORMULAR_ROW.ITEM_NO||',e.cpny_id,A.EMPID,A.PA_MONTH,e.EMP_TYPE_CODE,'||
    ' A.PAY_AREA_CD,''无'','''||FORMULAR_ROW.MAP_CODE||''' PAY_ITEM,A.'||
       FORMULAR_ROW.ITEM_ID||
        ','''', SYSDATE, SYSDATE,''ADMIN'', ''Y'',A.PAY_AREA_NO  FROM '|| V_PAY_PAY_HIST||' A, hr_employee_for_cal E'||
       '   WHERE A.PERSON_ID = E.PERSON_ID AND A.PAY_AREA_CD IS NOT NULL and a.pa_month= '''||AS_MONTH ||

       ''' AND  A.'||FORMULAR_ROW.ITEM_ID||' <> 0 '
       ||' AND A.PAY_AREA_NO = '''||V_PAY_AREA_NO

       ||''' AND A.EMPTYPE_GROUPNO ='''||V_JOB_TP_GR
       ||''' and a.cpny_id='''||  AS_CPNY||'''';

      ELSE
       STR :=  'INSERT INTO PAY_PAY_HIST (ITEM_NO,SUBSD_CD,EMPNO,PAYMNT_MON,JOB_TP,PAY_AREA_CD,GR_CD,PAY_CD,PAYMNT_AMT,REMK,RGST_DTIME,UPDT_DTIME,UPDT_USER,USE_YN) SELECT /*+ordered */'||FORMULAR_ROW.ITEM_NO||',e.cpny_id,A.EMPID,A.PA_MONTH,e.EMP_TYPE_CODE,'''||
   AS_CPNY||''',''无'','''||FORMULAR_ROW.MAP_CODE||''' PAY_ITEM,A.'||
       FORMULAR_ROW.ITEM_ID||
        ','''', SYSDATE, SYSDATE,''ADMIN'', ''Y''  FROM '|| V_PAY_PAY_HIST||' A, hr_employee_for_cal E'||
       '   WHERE A.PERSON_ID = E.PERSON_ID and a.pa_month= '''||AS_MONTH ||
       ''' AND  A.'||FORMULAR_ROW.ITEM_ID||' <> 0 '
       ||' AND A.EMPTYPE_GROUPNO ='''||V_JOB_TP_GR
       ||''' and a.cpny_id='''||  AS_CPNY||'''';


      END IF;

       cnt := 1+   cnt;
       --     DBMS_OUTPUT.PUT_LINE(cnt);
      --          DBMS_OUTPUT.PUT_LINE(STR);
           EXECUTE IMMEDIATE STR;

   END LOOP;


  COMMIT;


    exception when others then
         raise_application_error('-20001','Error:get_field_IsExist!'+STR);
end;
/

