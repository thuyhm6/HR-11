CREATE OR REPLACE FUNCTION "GET_FINAL_G_P"(
 IN_PERSON_ID VARCHAR2,IN_AR_DATE_STR VARCHAR2,IN_CPNY_ID VARCHAR2
)
RETURN VARCHAR
IS
V_POST_DIFF   VARCHAR2(10);
V_POST_DIFF_Y   VARCHAR2(10);
V_POST_DIFF_N   VARCHAR2(10);
/******************************************************************************

  根据person_id返回最新的g/p

******************************************************************************/
BEGIN
   BEGIN
     SELECT  CASE
             WHEN SUBSTR(SC.DESCRIPTION, 0, 1) = 'P' THEN 'P'
             WHEN SUBSTR(SC.DESCRIPTION, 0, 1) = 'G' THEN 'G'
             ELSE ''
            END
     INTO V_POST_DIFF_Y FROM AR_DETAIL_TSTO_APPLY AR,SY_CODE SC
     WHERE AR.POST_GRADE_NO = SC.CODE_NO(+)
       AND AR.AR_DATE_STR = IN_AR_DATE_STR
       AND AR.NULL_FLAG=1
       AND AR.DELETE_FLAG=1
       AND AR.PERSON_ID=IN_PERSON_ID
       AND rownum=1;
      SELECT  CASE
             WHEN SUBSTR(SC.DESCRIPTION, 0, 1) = 'P' THEN 'P'
             WHEN SUBSTR(SC.DESCRIPTION, 0, 1) = 'G' THEN 'G'
             ELSE ''
            END
     INTO V_POST_DIFF_N FROM HR_EMPLOYEE AR,SY_CODE SC
     WHERE AR.POST_GRADE_NO = SC.CODE_NO(+)
       AND AR.PERSON_ID = IN_PERSON_ID;
   IF V_POST_DIFF_Y IS NULL THEN
      V_POST_DIFF :=V_POST_DIFF_Y;
   ELSE
      V_POST_DIFF :=V_POST_DIFF_N;
   END IF;
   END;
    RETURN  V_POST_DIFF ;
END;
/

