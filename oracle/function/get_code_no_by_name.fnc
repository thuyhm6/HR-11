CREATE OR REPLACE FUNCTION "GET_CODE_NO_BY_NAME"
(
  IN_CODE_NAME IN VARCHAR2,
  IN_PARENT_CODE VARCHAR2
) RETURN VARCHAR2 IS
  OUT_CODE_NO VARCHAR2(200) ;
  /******************************************************************************
   NAME    :    -- GET_DEPTNO_BY_NAME
   PURPOSE :    -- 根据DEPT_NAME和父级部门NO范围（主要用于江玛门店deptno）
   IMPUT   :    -- IN_DEPT_NAME部门名称,IN_LANGUAGE 语言类型ID，父级范围内
   OUTPUT  :    -- OUT_DEPT_NO
   Author  :    -- lufeng
   CreateDate : -- 2013-11-01 16:57:33
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
  ******************************************************************************/
BEGIN
  BEGIN
     SELECT max(CODE_NO)
       INTO OUT_CODE_NO
       FROM (SELECT CODE_NO,
                    get_global_name(CODE_NO, 'zh') CODE_NAME,
                    PARENT_CODE_NO,
                    get_global_name(PARENT_CODE_NO, 'zh') PARENT_CODE_NAME
               FROM SY_CODE
              WHERE PARENT_CODE_NO = IN_PARENT_CODE) TT
      WHERE 1 = 1
        AND CODE_NAME = IN_CODE_NAME;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      OUT_CODE_NO := IN_CODE_NAME;
  END;

  IF OUT_CODE_NO IS NULL THEN
     OUT_CODE_NO := IN_CODE_NAME;
  END IF;

  RETURN OUT_CODE_NO;
END GET_CODE_NO_BY_NAME;
/

