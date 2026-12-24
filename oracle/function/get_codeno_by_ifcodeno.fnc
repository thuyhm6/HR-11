CREATE OR REPLACE FUNCTION "GET_CODENO_BY_IFCODENO"
(
  IN_CODE_NO IN VARCHAR2,
  IN_PARENT_CODE IN VARCHAR2,
  IN_CPNY_ID IN VARCHAR2
) RETURN VARCHAR2 IS
  OUT_CODE_NO VARCHAR2(200) ;
  /******************************************************************************
   NAME    :    -- GET_DEPTNO_BY_NAME
   PURPOSE :    -- 接口传过来的code映射为hr系统本地维护的code
   IMPUT   :    -- IN_CODE_NO 接口穿过来的code IN_PARENT_CODE 接口传过来code的父级code,IN_CPNY_ID公司编码
   OUTPUT  :    -- CHR_CODE_NO
   Author  :    -- weizhengchen
   CreateDate : -- 2014-06-09
   UpdateDate : --
  ******************************************************************************/
BEGIN
  BEGIN
     SELECT CHR_CODE_NO
       INTO OUT_CODE_NO
       FROM SY_CODE_IF SY
      WHERE SY.CODE_TYPE = IN_PARENT_CODE
      AND SY.CODE = IN_CODE_NO
      AND SY.SUBSIDIARY_CODE = IN_CPNY_ID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      OUT_CODE_NO := '-1';
  END;

  IF OUT_CODE_NO = '-1' THEN
    BEGIN
      SELECT CHR_CODE_NO
           INTO OUT_CODE_NO
           FROM SY_CODE_IF SY
          WHERE SY.CODE_TYPE = IN_PARENT_CODE || '_1'
          AND SY.CODE = IN_CODE_NO
          AND SY.SUBSIDIARY_CODE = 'COMMON';
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        OUT_CODE_NO := '-1';
    END;
  END IF;

  IF OUT_CODE_NO = '-1' THEN
     OUT_CODE_NO := IN_CODE_NO;
  END IF;

  RETURN OUT_CODE_NO;
END GET_CODENO_BY_IFCODENO;
/

