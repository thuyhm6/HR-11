CREATE OR REPLACE FUNCTION "GET_WORK_AREA_NAME" (IN_CPNY_ID IN VARCHAR2,IN_WORK_AREA_NO IN VARCHAR2,IN_LANGUAGE VARCHAR2)
   RETURN VARCHAR2
IS
   OUT_WORK_AREA_NAME   VARCHAR2 (200);

/******************************************************************************
   NAME    :    -- GET_WORK_AREA_NAME
   PURPOSE :    -- 获取工作地名称
   IMPUT   :    -- IN_COST_CENTER_NO 部门名称,  IN_LANGUAGE 语言
   OUTPUT  :    -- none
   Author  :    -- system
   CreateDate : -- 2015-09-18 14:57:33
	 UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
******************************************************************************/

BEGIN
   BEGIN
      SELECT A.CODE_NAME
        INTO OUT_WORK_AREA_NAME
        FROM ORG_WORK_AREA A
       WHERE A.CODE_NO = IN_WORK_AREA_NO
         AND A.CPNY_ID = IN_CPNY_ID
         AND ROWNUM = 1;
   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         OUT_WORK_AREA_NAME := '';
   END;

   RETURN OUT_WORK_AREA_NAME;
END GET_WORK_AREA_NAME;
/

