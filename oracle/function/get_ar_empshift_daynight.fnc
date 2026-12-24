CREATE OR REPLACE FUNCTION "GET_AR_EMPSHIFT_DAYNIGHT" (IN_PERSON_ID   VARCHAR2,
                                                      IN_AR_DATE_STR VARCHAR2,
                                                      IN_CPNY_ID     VARCHAR2)
  RETURN VARCHAR2 IS
  VAR_DAYNIGHT VARCHAR2(30);
  VAR_SHIFTNO VARCHAR2(30);
  VAR_FROMTIME DATE;
  VAR_TOTIME DATE;
  VAR_TEMP VARCHAR2(30);

  /******************************************************************************
      根据日期 工号 取得当天是夜班还是白班

  ******************************************************************************/
BEGIN
     SELECT  GET_AR_SHIFTNO(IN_PERSON_ID,  IN_AR_DATE_STR,  IN_CPNY_ID  )
            INTO VAR_SHIFTNO FROM dual ;

 SELECT MIN(BEGIN_DAY_OFFSET +
               TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(FROM_TIME, 'HH24:mi:ss'), 'YYYY/MM/DD HH24:mi:ss')),
           MAX(END_DAY_OFFSET +
               TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(TO_TIME, 'HH24:mi:ss'),'YYYY/MM/DD HH24:mi:ss') )
       INTO VAR_FROMTIME , VAR_TOTIME
      FROM AR_SHIFT020
     WHERE SHIFT_NO = VAR_SHIFTNO;
   --  DBMS_OUTPUT.PUT_LINE('---------VAR_FROMTIME-----------: ' ||to_CHAR( VAR_FROMTIME,'YYYY/MM/DD HH24:mi:ss') );
   --  DBMS_OUTPUT.PUT_LINE('---------VAR_TOTIME-----------: ' ||to_CHAR( VAR_TOTIME,'YYYY/MM/DD HH24:mi:ss') );
   --  BMS_OUTPUT.PUT_LINE('--------- -----------: ' ||to_CHAR( ( TO_DATE(IN_AR_DATE_STR ||' 00:00:00' , 'YYYY/MM/DD HH24:mi:ss')+1 ),'YYYY/MM/DD HH24:mi:ss') );

      IF    ( TO_DATE( IN_AR_DATE_STR ||' 00:00:00' , 'YYYY/MM/DD HH24:mi:ss')+1 ) >= VAR_FROMTIME
        AND ( TO_DATE( IN_AR_DATE_STR ||' 00:00:00' , 'YYYY/MM/DD HH24:mi:ss')+1 )<= VAR_TOTIME
      THEN

          VAR_DAYNIGHT:='NIGHT';
      ELSE
          VAR_DAYNIGHT:='DAY';
      END IF ;



  RETURN VAR_DAYNIGHT;
END;
/

