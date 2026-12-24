CREATE OR REPLACE FUNCTION AR_GET_DAY_HOURS(IN_PERSON_ID VARCHAR2,IN_DATE_STR VARCHAR2)
  RETURN NUMBER IS

  VAR_HOURS       NUMBER := 8;
  VAR_POST_FAMILY VARCHAR2(20);
  VAR_CPNY_ID     VARCHAR2(20);
  VAR_DATE_STR    VARCHAR2(20);
  VAR_LENGTH      NUMBER := 0;
  VAR_SHIFT_NO    VARCHAR2(20);
  VAR_SHIFT_BEGIN_TIME DATE;
  VAR_SHIFT_END_TIME   DATE;
  /******************************************************************************
     NAME:       AR_GET_DAY_HOURS
     PURPOSE:   一天时长
  
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        10/11/2016  wl               1. Created this function.
  
     NOTES:
  ******************************************************************************/
BEGIN
  BEGIN
  VAR_DATE_STR := REPLACE(REPLACE(SUBSTR(IN_DATE_STR,'0','10'),'-','/'),'.','/');
    SELECT POST_FAMILY_NO, CPNY_ID
      INTO VAR_POST_FAMILY, VAR_CPNY_ID
      FROM HR_EMP_HISTORY_STATUS
     WHERE PERSON_ID = IN_PERSON_ID
     AND   DATE_STR = VAR_DATE_STR;
    /*获取当天班次*/
    SELECT GET_AR_SHIFTNO(IN_PERSON_ID, VAR_DATE_STR, VAR_CPNY_ID)
      INTO VAR_SHIFT_NO
      FROM DUAL;
    /*获取班次开始结束时间*/  
    SELECT MIN(BEGIN_DAY_OFFSET
       + TO_DATE(VAR_DATE_STR || ' ' ||
                 TO_CHAR(FROM_TIME, 'HH24:mi:ss'),
                 'YYYY/MM/DD HH24:mi:ss')) FROM_TIME,
       MAX(END_DAY_OFFSET
       + TO_DATE(VAR_DATE_STR || ' ' ||
                 TO_CHAR(TO_TIME, 'HH24:mi:ss'),
                 'YYYY/MM/DD HH24:mi:ss')) TO_TIME
      INTO VAR_SHIFT_BEGIN_TIME,VAR_SHIFT_END_TIME
      FROM AR_SHIFT020
     WHERE SHIFT_NO = VAR_SHIFT_NO;
     
    select GET_AR_LEAVE_LENGTH(IN_PERSON_ID,
                               VAR_CPNY_ID,
                               VAR_SHIFT_BEGIN_TIME,
                               VAR_SHIFT_END_TIME,
                               '26')
      INTO VAR_LENGTH
      from dual;
      
    WHILE VAR_LENGTH <= 0 LOOP    
      /*取下一天日期*/
      VAR_DATE_STR := TO_CHAR(TO_DATE(VAR_DATE_STR,'YYYY-MM-DD')+1,'YYYY-MM-DD');   
      /*重新获取当天班次*/
      SELECT GET_AR_SHIFTNO(IN_PERSON_ID, VAR_DATE_STR, VAR_CPNY_ID)
        INTO VAR_SHIFT_NO
        FROM DUAL;
      /*重新班次开始结束时间*/   
      SELECT MIN(BEGIN_DAY_OFFSET
       + TO_DATE(VAR_DATE_STR || ' ' ||
                 TO_CHAR(FROM_TIME, 'HH24:mi:ss'),
                 'YYYY/MM/DD HH24:mi:ss')) FROM_TIME,
       MAX(END_DAY_OFFSET
       + TO_DATE(VAR_DATE_STR || ' ' ||
                 TO_CHAR(TO_TIME, 'HH24:mi:ss'),
                 'YYYY/MM/DD HH24:mi:ss')) TO_TIME
       INTO VAR_SHIFT_BEGIN_TIME,VAR_SHIFT_END_TIME
       FROM AR_SHIFT020
      WHERE SHIFT_NO = VAR_SHIFT_NO;
      
      SELECT GET_AR_LEAVE_LENGTH(IN_PERSON_ID,
                                 VAR_CPNY_ID,
                                 VAR_SHIFT_BEGIN_TIME,
                                 VAR_SHIFT_END_TIME,
                                 '26')
      INTO VAR_LENGTH
      from dual;
       
      DBMS_OUTPUT.PUT_LINE('VAR_DATE_STR=' || VAR_DATE_STR);  
      END LOOP;  
      
    IF VAR_HOURS > VAR_LENGTH THEN
      VAR_HOURS := VAR_LENGTH;
    END IF;
    IF VAR_SHIFT_NO = '90000531' THEN
      VAR_HOURS := 5.35;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      VAR_HOURS := 8;
  END;
  RETURN VAR_HOURS;
END AR_GET_DAY_HOURS;
/

