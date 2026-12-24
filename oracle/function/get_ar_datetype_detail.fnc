CREATE OR REPLACE FUNCTION "GET_AR_DATETYPE_DETAIL" (IN_PERSON_ID   VARCHAR2,
                                                    IN_AR_DATE_STR VARCHAR2,
                                                    IN_CPNY_ID     VARCHAR2)
  RETURN NUMBER IS
  VAR_SHIFT_TYPE        NUMBER;
  VAR_DATETYPE_CALENDAR NUMBER;
  VAR_DATETYPE          NUMBER;
  /******************************************************************************
     NAME:       GET_AR_DATETYPE_DETAIL
     PURPOSE:    根据日期与员工号取出员工该天的日期类型

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        03/19/2015   weizhengchen       1. Created this function.

  ******************************************************************************/
BEGIN

  BEGIN
      -- 先取个人日历表中的数据类型
      IF IN_CPNY_ID = 'HTSV' THEN
        SELECT TYPEID
          INTO VAR_DATETYPE_CALENDAR
          FROM AR_SCHEDULE_HTSV
         WHERE AR_DATE_STR = replace(replace(IN_AR_DATE_STR,'-','/'),'.','/')
           AND PERSON_ID = IN_PERSON_ID;
      ELSIF IN_CPNY_ID = 'HAE' THEN
        SELECT TYPEID
          INTO VAR_DATETYPE_CALENDAR
          FROM AR_SCHEDULE_HAE
         WHERE AR_DATE_STR = replace(replace(IN_AR_DATE_STR,'-','/'),'.','/')
           AND PERSON_ID = IN_PERSON_ID;
      END IF;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        VAR_DATETYPE_CALENDAR := NULL;
  END;
  
  IF VAR_DATETYPE_CALENDAR IS NULL THEN
    BEGIN
      -- 先取班组日历表中的数据类型
      SELECT TYPEID
        INTO VAR_DATETYPE_CALENDAR
        FROM AR_CALENDER_GROUP
       WHERE AR_DATE_STR = IN_AR_DATE_STR
         AND CPNY_ID = IN_CPNY_ID
         AND GROUP_ID = (SELECT SHIFT_GROUP
                           FROM HR_EMP_HISTORY_STATUS
                          WHERE PERSON_ID = IN_PERSON_ID
                            AND DATE_STR = replace(replace(IN_AR_DATE_STR,'-','/'),'.','/')
                            AND CPNY_ID = IN_CPNY_ID);
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        VAR_DATETYPE_CALENDAR := NULL;
    END;
  END IF;
  
  IF VAR_DATETYPE_CALENDAR IS NULL THEN
    BEGIN
      -- 取公司日历表中的数据类型
      SELECT TYPEID
        INTO VAR_DATETYPE_CALENDAR
        FROM AR_CALENDER
       WHERE DDATE = TO_DATE(replace(replace(IN_AR_DATE_STR,'-','/'),'.','/'), 'YYYY/MM/DD')
         AND CPNY_ID = IN_CPNY_ID;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        VAR_DATETYPE_CALENDAR := NULL;
    END;
  END IF;

  -- 如果为节假日更新数据类型为法定假加班
  IF VAR_DATETYPE_CALENDAR = 1442 THEN
    VAR_DATETYPE := 1442; --节假日
    RETURN  VAR_DATETYPE;
  END IF ;

  --如果判断为待薪假 则系统后台返回公休
  IF VAR_DATETYPE_CALENDAR = 90000425 THEN
    VAR_DATETYPE := 90000425; --公休
    RETURN  VAR_DATETYPE;
  END IF ;

  BEGIN
    SELECT 1
      INTO VAR_SHIFT_TYPE
      FROM DUAL
      WHERE GET_AR_SHIFTNO(IN_PERSON_ID, IN_AR_DATE_STR, IN_CPNY_ID) IN ('14015838','90000485','90000481'); --HaMinhThuy 2021/12/28
     --WHERE GET_GLOBAL_NAME(GET_AR_SHIFTNO(IN_PERSON_ID, IN_AR_DATE_STR, IN_CPNY_ID),'zh') LIKE '%休息%';
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_SHIFT_TYPE := 0;
  END;

   IF VAR_SHIFT_TYPE = 1 THEN
    VAR_DATETYPE := 1441; --公休
   ELSE
    VAR_DATETYPE := 1440; --平日
   END IF;

  RETURN VAR_DATETYPE;
END;
/

