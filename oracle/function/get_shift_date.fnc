CREATE OR REPLACE FUNCTION "GET_SHIFT_DATE" (IN_PERSON_ID VARCHAR2,IN_CPNY_ID VARCHAR2,IN_DATE_STR VARCHAR2,IN_FLAG VARCHAR2)
RETURN  DATE IS



VAR_DATE DATE;
VAR_SHIFTNO   NUMBER;

BEGIN

     BEGIN
       SELECT GET_AR_SHIFTNO(IN_PERSON_ID, IN_DATE_STR,IN_CPNY_ID)
         INTO VAR_SHIFTNO
         FROM DUAL;
     EXCEPTION
       WHEN NO_DATA_FOUND THEN

         VAR_SHIFTNO := 10;
     END;

     IF  IN_FLAG='S' THEN
       SELECT  TO_DATE(to_char(to_date(IN_DATE_STR, 'yyyy-mm-dd')-1 ,
                        'yyyy-mm-dd') ||
                TO_CHAR(b.FROM_TIME, ' HH24:MI'),
                'YYYY-MM-DD HH24:MI') + b.BEGIN_DAY_OFFSET   INTO VAR_DATE
			  FROM AR_SHIFT010 A,
			       AR_SHIFT020 B
			        WHERE A.SHIFT_NO = B.SHIFT_NO
              AND A.DATATYPE = 1440
              AND B.SHIFT_NO = VAR_SHIFTNO;

     ELSE
         SELECT
			     TO_DATE(to_char(to_date(IN_DATE_STR, 'yyyy-mm-dd')-1 ,
                        'yyyy-mm-dd') ||
                TO_CHAR(b.TO_TIME, ' HH24:MI'),
                'YYYY-MM-DD HH24:MI') + b.END_DAY_OFFSET TO_TIME  INTO VAR_DATE
			  FROM AR_SHIFT010 A,
			       AR_SHIFT020 B
			 WHERE A.SHIFT_NO = B.SHIFT_NO

			   AND A.DATATYPE = 1440
       AND B.SHIFT_NO = VAR_SHIFTNO;

     END IF;

     RETURN    VAR_DATE;


END;
/

