CREATE OR REPLACE FUNCTION "GET_COST_CENTER_NAME" (IN_CPNY_ID IN VARCHAR2,IN_COST_CENTER_NO IN VARCHAR2,IN_LANGUAGE VARCHAR2)
   RETURN VARCHAR2
IS
   OUT_COST_CENTER_NAME   VARCHAR2 (200);

/******************************************************************************
   NAME    :    -- GET_COST_CENTER_NAME
   PURPOSE :    -- 获取成本中心名称
   IMPUT   :    -- IN_COST_CENTER_NO 部门名称,  IN_LANGUAGE 语言
   OUTPUT  :    -- none
   Author  :    -- system
   CreateDate : -- 2015-09-18 14:57:33
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
******************************************************************************/

BEGIN
   BEGIN
    IF IN_LANGUAGE = 'zh' THEN
      SELECT A.CODE_NAME
        INTO OUT_COST_CENTER_NAME
        FROM ORG_COST_CENTER A
       WHERE A.CODE_NO = IN_COST_CENTER_NO
         AND A.CPNY_ID = IN_CPNY_ID
         AND ROWNUM = 1;
     ELSIF IN_LANGUAGE = 'en' THEN
      SELECT A.CODE_ENG_NAME
        INTO OUT_COST_CENTER_NAME
        FROM ORG_COST_CENTER A
       WHERE A.CODE_NO = IN_COST_CENTER_NO
         AND A.CPNY_ID = IN_CPNY_ID
         AND ROWNUM = 1;
     ELSIF IN_LANGUAGE = 'ko' THEN
      SELECT A.CODE_KOREAN_NAME
        INTO OUT_COST_CENTER_NAME
        FROM ORG_COST_CENTER A
       WHERE A.CODE_NO = IN_COST_CENTER_NO
         AND A.CPNY_ID = IN_CPNY_ID
         AND ROWNUM = 1;
     ELSE
      SELECT A.CODE_VIETNAMESE_NAME
        INTO OUT_COST_CENTER_NAME
        FROM ORG_COST_CENTER A
       WHERE A.CODE_NO = IN_COST_CENTER_NO
         AND A.CPNY_ID = IN_CPNY_ID
         AND ROWNUM = 1;
     END IF;
   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         OUT_COST_CENTER_NAME := '';
   END;

   RETURN OUT_COST_CENTER_NAME;
END GET_COST_CENTER_NAME;
/

