CREATE OR REPLACE FUNCTION "GET_AR_SHIFT_TIME_U" (
   in_shift_no         VARCHAR2,
   in_ar_date_str       VARCHAR2,
   in_cpny_id           VARCHAR2,
   in_type_str           VARCHAR2
)
   RETURN VARCHAR
IS
   var_last_time   VARCHAR(20);
   var_first_time   VARCHAR(20);
/******************************************************************************
   NAME    :    -- GET_AR_SHIFT_START_TIME
   PURPOSE :    -- 得到此员工某一天的班次的开始时间
   IMPUT   :    -- in_person_id 员工号, in_ar_date_str 日期,  IN_CPNY_ID 公司ID
   OUTPUT  :    -- none
   Author  :    -- system
   CreateDate : -- 2013-09-17 17:07:52
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

******************************************************************************/
BEGIN




      BEGIN
        IF in_shift_no NOT IN ('14013824','14013832','14013826','14013834','14013825','14013833','14013831','14013839') THEN
              SELECT TO_CHAR(MIN(BEGIN_DAY_OFFSET
                        + TO_DATE(in_ar_date_str|| ' ' ||
                                  TO_CHAR(FROM_TIME, 'HH24:mi:ss'),
                                  'YYYY/MM/DD HH24:mi:ss')),'YYYY/MM/DD HH24:mi:ss') FROM_TIME,
                    TO_CHAR(MAX(END_DAY_OFFSET +
                        TO_DATE(in_ar_date_str || ' ' ||
                                TO_CHAR(TO_TIME, 'HH24:mi:ss'),
                                'YYYY/MM/DD HH24:mi:ss')),'YYYY/MM/DD HH24:mi:ss') TO_TIME
               INTO var_first_time, var_last_time
               FROM AR_SHIFT020
              WHERE SHIFT_NO = in_shift_no;
        ELSE
            SELECT TO_CHAR(MIN(BEGIN_DAY_OFFSET
                        + TO_DATE(in_ar_date_str|| ' ' ||
                                  TO_CHAR(FROM_TIME, 'HH24:mi:ss'),
                                  'YYYY/MM/DD HH24:mi:ss')),'YYYY/MM/DD HH24:mi:ss') FROM_TIME,
                    TO_CHAR(MAX(END_DAY_OFFSET+
                        TO_DATE(in_ar_date_str || ' ' ||
                                TO_CHAR(TO_TIME, 'HH24:mi:ss'),
                                'YYYY/MM/DD HH24:mi:ss'))-1,'YYYY/MM/DD HH24:mi:ss') TO_TIME
               INTO var_first_time, var_last_time
               FROM AR_SHIFT020
              WHERE SHIFT_NO = in_shift_no;
         END IF;
      EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            var_last_time := to_char(sysdate,'yyyy-mm-dd HH24:MI:SS');
            var_first_time := to_char(sysdate,'yyyy-mm-dd HH24:MI:SS');
      END;
IF in_type_str = 'FIRST' THEN
   RETURN var_first_time;
   ELSE
    RETURN var_last_time;
   END IF;
END ;
/

