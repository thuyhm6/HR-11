CREATE OR REPLACE FUNCTION "GET_CODENAME_BY_CODENO"
(
  IN_CODE_NO IN VARCHAR2,
  IN_LANGUAGE VARCHAR2
) RETURN VARCHAR2 IS
  OUT_CODE_NAME VARCHAR2(200) ;
  /******************************************************************************
   NAME    :    -- GET_DEPTNO_BY_NAME
   PURPOSE :    -- 接口传过来的code映射为hr系统本地维护的code
   IMPUT   :    -- IN_CODE_NO 接口穿过来的code IN_PARENT_CODE 接口传过来code的父级code
   OUTPUT  :    -- CHR_CODE_NO
   Author  :    -- weizhengchen
   CreateDate : -- 2014-06-09
   UpdateDate : --
  ******************************************************************************/
BEGIN
  BEGIN
     SELECT CONTENT
       INTO OUT_CODE_NAME
       FROM SY_GLOBAL_NAME SY
      WHERE SY.LANGUAGE = IN_LANGUAGE
      AND SY.NO = IN_CODE_NO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      OUT_CODE_NAME := IN_CODE_NO;
  END;

  IF OUT_CODE_NAME IS NULL THEN
     OUT_CODE_NAME := IN_CODE_NO;
  END IF;

  RETURN OUT_CODE_NAME;
END GET_CODENAME_BY_CODENO;
/

