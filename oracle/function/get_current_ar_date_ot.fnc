CREATE OR REPLACE FUNCTION "GET_CURRENT_AR_DATE_OT" (V_CPNY_ID VARCHAR2,
                                                       V_PERSON_ID VARCHAR2,
                                                       V_FLAG VARCHAR2)--S:考勤月开始日期   E:考勤月结束日期
   RETURN DATE
IS
   var_current_ar_month           VARCHAR2(6);
   var_mo_lock_flag               char(1) := '0';
   var_current_ar_date            DATE;
   var_get_lock_flag_sql          VARCHAR2(500);
/******************************************************************************

   NAME    :    -- GET_CURRENT_AR_START_DATE
   PURPOSE :    -- 依据法人参数,获取当前考勤月开始日期，如上月考勤未锁定，当前考勤月为上月
   IMPUT   :    --
   OUTPUT  :    -- date
   Author  :    -- WANGQIANG
   CreateDate : -- 2014-07-30
******************************************************************************/
BEGIN
   BEGIN
     --获取当前考勤月
     SELECT get_ar_month_lge(SYSDATE,V_CPNY_ID,GET_AR_STATNO(V_PERSON_ID, V_CPNY_ID))
            INTO var_current_ar_month FROM DUAL;
     --获取上个考勤月考勤是否锁定的标识
     BEGIN
      var_get_lock_flag_sql := 'SELECT ATT_APPLY_LOCK_FLAG FROM PA_PROGRESS A' ||
               ' WHERE A.PA_MONTH_STR = TO_CHAR( add_months(TO_DATE(:var_current_ar_month,''YYYYMM''),-1),''YYYYMM'')' ||
               ' AND A.CPNY_ID = :V_CPNY_ID AND A.STAT_NO = GET_AR_STATNO(:V_PERSON_ID1, :V_CPNY_ID1) ';
       IF V_CPNY_ID = 'LGECH' THEN
         var_get_lock_flag_sql := var_get_lock_flag_sql || ' AND A.AR_DEPT_NO = (SELECT PAY_AREA_CD FROM HR_EMPLOYEE WHERE PERSON_ID = :V_PERSON_ID) ';
       END IF;
       EXECUTE IMMEDIATE var_get_lock_flag_sql
               INTO var_mo_lock_flag
               USING var_current_ar_month,V_CPNY_ID,V_PERSON_ID,V_CPNY_ID,V_PERSON_ID;
     EXCEPTION
      WHEN OTHERS
      THEN
      var_mo_lock_flag := '0';
     END;
     --未锁定或者未查询到，当前月为上月
     IF var_mo_lock_flag = 0 THEN
       var_current_ar_month := TO_CHAR(add_months(TO_DATE(var_current_ar_month,'YYYYMM'),-1),'YYYYMM');
     END IF;
     --S获取开始日期，E获取结束日期
     IF V_FLAG = 'S' THEN
        var_current_ar_date := get_ar_start_date(var_current_ar_month,
                                           	V_CPNY_ID,
                                            GET_AR_STATNO(V_PERSON_ID, V_CPNY_ID));
     ELSE
        var_current_ar_date := get_ar_end_date(var_current_ar_month,
                                           	V_CPNY_ID,
                                            GET_AR_STATNO(V_PERSON_ID, V_CPNY_ID));
     END IF;
   EXCEPTION
      WHEN OTHERS
      THEN
      --失败处理。。。不确定该怎么处理
      SELECT get_ar_month_lge(SYSDATE,V_CPNY_ID,GET_AR_STATNO(V_PERSON_ID, V_CPNY_ID))
            INTO var_current_ar_month FROM DUAL;
   END;
   IF  var_current_ar_date IS NULL THEN
   var_current_ar_date := TO_DATE(TO_CHAR(SYSDATE,'YYYY-MM-DD'),'YYYY-MM-DD');
   END IF;
   RETURN var_current_ar_date;
END ;
/

