CREATE OR REPLACE FUNCTION "GET_AR_DATETYPE_REAL" (IN_PERSON_ID   VARCHAR2,
                                                    IN_AR_DATE_STR VARCHAR2,
                                                    IN_CPNY_ID     VARCHAR2)
  RETURN NUMBER IS
  VAR_SHIFT_TYPE        NUMBER;
  VAR_DATETYPE_CALENDAR NUMBER;
  VAR_DATETYPE          NUMBER;
  /******************************************************************************
     NAME:       GET_AR_DATETYPE_DETAIL
     PURPOSE:    根据日期？？工？取出？工？天的日期？型

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        03/19/2015   weizhengchen       1. Created this function.

  ******************************************************************************/
BEGIN

  BEGIN
      -- 先取？人日？表中的？据？型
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
      -- 先取班？日？表中的？据？型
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
      -- 取公司日？表中的？据？型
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

  -- 如果？？假日更新？据？型？法定假加班
  IF VAR_DATETYPE_CALENDAR = 1442 THEN
    VAR_DATETYPE := 1442; --？假日
    RETURN  VAR_DATETYPE;
  END IF ;

  --如果判？？待薪假 ？系？后台返回公休
  IF VAR_DATETYPE_CALENDAR = 90000425 THEN
    VAR_DATETYPE := 90000425; --公休
    RETURN  VAR_DATETYPE;
  END IF ;

  RETURN VAR_DATETYPE;
END;
/

