CREATE OR REPLACE FUNCTION get_last_evam (in_PERSON_ID    IN VARCHAR2,
                                          in_AR_FROM_DATE IN VARCHAR2,
                                          in_AR_TO_DATE   IN VARCHAR2)
  RETURN VARCHAR2 IS
  v_eva VARCHAR2(1000);

  /******************************************************************************
     NAME    :    -- get_last_eva
     PURPOSE :    -- 获取时间段内评价等级 并 拼接在一起
     IMPUT   :    -- SHIFT_NO 班次
     OUTPUT  :    -- none
     Author  :    -- LT
     CreateDate : -- 2016-03-16
  ******************************************************************************/
  CURSOR CUR_eva IS
    SELECT EVS.FINAL_GRADE
      FROM EVS_OBJECT EVS, sy_code SC
     WHERE EVS.PERSON_ID = in_PERSON_ID
       AND EVS.ACTIVITY = '14015361'
       AND SC.CODE_NO = EVS.EVS_MONTH
       AND EVS_TYPE = 'ability'
       AND EVS_YEAR BETWEEN
           TO_CHAR(TO_DATE(in_AR_FROM_DATE, 'YYYY/MM/DD'), 'YYYY') AND
           TO_CHAR(TO_DATE(in_AR_TO_DATE, 'YYYY/MM/DD'), 'YYYY')
     order by EVS_YEAR;

BEGIN
  FOR EVAS IN CUR_eva LOOP
    v_eva:=v_eva||EVAS.FINAL_GRADE;

  END LOOP;

  RETURN v_eva;
END get_last_evam;
/

