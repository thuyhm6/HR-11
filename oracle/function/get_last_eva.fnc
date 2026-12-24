CREATE OR REPLACE FUNCTION "GET_LAST_EVA" (IN_PERSON_ID    IN VARCHAR2,
                                          IN_AR_FROM_DATE IN VARCHAR2,
                                          IN_AR_TO_DATE   IN VARCHAR2)
  RETURN VARCHAR2 IS
  V_EVA VARCHAR2(1000);

  /******************************************************************************
     NAME    :    -- get_last_eva
     PURPOSE :    -- 获取时间段内评价等级 并 拼接在一起
     IMPUT   :    -- SHIFT_NO 班次
     OUTPUT  :    -- none
     Author  :    -- LT
     CreateDate : -- 2016-03-16
  ******************************************************************************/
  CURSOR CUR_EVA IS
    SELECT EVS.FINAL_GRADE
      FROM EVS_OBJECT EVS, SY_CODE SC
     WHERE EVS.PERSON_ID = IN_PERSON_ID
       AND EVS.ACTIVITY = '14015361'
       AND SC.CODE_NO = EVS.EVS_MONTH
       AND EVS_TYPE = 'ability'
       AND EVS_YEAR BETWEEN
           TO_CHAR(TO_DATE(in_AR_FROM_DATE, 'YYYY/MM/DD'), 'YYYY') AND
           TO_CHAR(TO_DATE(in_AR_TO_DATE, 'YYYY/MM/DD'), 'YYYY')
     ORDER BY EVS_YEAR;

BEGIN
  FOR EVAS IN CUR_EVA LOOP
    V_EVA:=V_EVA||EVAS.FINAL_GRADE;

  END LOOP;

  RETURN V_EVA;
END;
/

