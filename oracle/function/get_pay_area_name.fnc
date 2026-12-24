CREATE OR REPLACE FUNCTION "GET_PAY_AREA_NAME" (
    IN_PAY_AREA_CD    VARCHAR2,
    IN_CPNY_ID        VARCHAR2
)
  RETURN VARCHAR2 IS
  VAR_PAY_AREA_NAME VARCHAR2(100);
/******************************************************************************
   NAME    :    -- GET_PAY_AREA_NAME---查询大区名称
   PURPOSE :    -- 依据法人CPNY_ID,大区编码PAY_AREA_CD查询大区名称
   IMPUT   :    -- IN_PAY_AREA_CD 大区编码,  IN_CPNY_ID 公司ID
   OUTPUT  :    -- none
   Author  :    -- lufeng
   CreateDate : -- 2014-09-01 16:57:33
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
******************************************************************************/
BEGIN
    /*SELECT HDN.CONTENT PAY_AREA_NAME
      INTO VAR_PAY_AREA_NAME
      FROM HR_DEPARTMENT HD
     WHERE HD.DEPTNO = HDN.DEPTNO
       AND HDN.LANGUAGE = 'zh'
       AND PAY_AREA_CD = IN_PAY_AREA_CD
       AND CPNY_ID = IN_CPNY_ID
       AND ROWNUM = 1;*/
   IF VAR_PAY_AREA_NAME is NULL THEN
      VAR_PAY_AREA_NAME := '';
   END IF;

   RETURN VAR_PAY_AREA_NAME;
END ;
/

