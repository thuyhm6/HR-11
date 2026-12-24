CREATE OR REPLACE FUNCTION "GET_AR_SHIFTNO" (
   in_person_id         VARCHAR2,
   in_ar_date_str       VARCHAR2,
   in_cpny_id           VARCHAR2
)
   RETURN NUMBER
IS
   var_shiftno   NUMBER;
   VAR_COUNT     NUMBER;
/******************************************************************************
   NAME    :    -- GET_AR_SHIFTNO
   PURPOSE :    -- 得到此员工的班次号
   IMPUT   :    -- in_person_id 员工号, in_ar_date_str 日期,  IN_CPNY_ID 公司ID
   OUTPUT  :    -- none
   Author  :    -- GET_AR_SHIFTNOsystem
   CreateDate : -- 2011-12-29 16:07:52
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

******************************************************************************/
BEGIN

    /*SELECT COUNT(*)
    INTO VAR_COUNT
    FROM USER_TABLES
   WHERE TABLE_NAME = 'AR_SCHEDULE_' || in_cpny_id;*/

	 VAR_COUNT := 1;

  IF VAR_COUNT > 0 THEN

   BEGIN
     -- 取排班表中的班次信息

     EXECUTE IMMEDIATE 'SELECT shift_no FROM AR_SCHEDULE_' || in_cpny_id
                    || ' WHERE person_id = :person_id AND  ar_date_str  = :ar_date_str '
                    INTO var_shiftno
                    USING in_person_id,replace(in_ar_date_str,'-','/') ;
    /*
      SELECT shift_no
        INTO var_shiftno
        FROM AR_SCHEDULE
       WHERE person_id = in_person_id
         AND ar_date_str = in_ar_date_str ;
    */

   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         var_shiftno := NULL;
   END;
END IF ;
   IF var_shiftno IS NULL
   THEN
      BEGIN
       -- 取班次日历表中班次信息,分法人的班次表
        SELECT shift_no
           INTO var_shiftno
           FROM AR_CALENDER_GROUP
         WHERE ar_date_str = replace(in_ar_date_str,'-','/')
            AND cpny_id = in_cpny_id
            --lipeng 2017/11/30 查找员工历史记录表中的当天班组班次
            AND GROUP_ID = (SELECT SHIFT_GROUP FROM HR_EMP_HISTORY_STATUS WHERE PERSON_ID=in_person_id AND DATE_STR = replace(in_ar_date_str,'-','/'));
            --And GROUP_ID=(Select SHIFT_NO From HR_EMPLOYEE Where PERSON_ID=in_person_id);
      EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            var_shiftno := NULL;
      END;
   END IF;
   IF var_shiftno IS NULL
   THEN
      BEGIN
       -- 取公司日历表中班次信息
         SELECT shift_no
           INTO var_shiftno
           FROM AR_CALENDER
          WHERE ddate = to_date(replace(in_ar_date_str,'-','/'), 'yyyy/mm/dd')
            AND cpny_id = in_cpny_id ;
      EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            var_shiftno := -1;
      END;
   END IF;

   RETURN var_shiftno;
END ;
/

