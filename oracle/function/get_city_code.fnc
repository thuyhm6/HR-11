CREATE OR REPLACE FUNCTION "GET_CITY_CODE" (IN_CODE_NO IN VARCHAR2)
   RETURN VARCHAR2
IS
   V_NAME   VARCHAR2 (50);

/******************************************************************************
   NAME    :    -- GET_CITY_NAME
   PURPOSE :    -- 依据CODE 获取name
   IMPUT   :    -- CITY CODE
   OUTPUT  :    -- CITY NAME
   Author  :    -- WEIZHENGCHEN
   CreateDate : -- 2014-07-15
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
******************************************************************************/

BEGIN
   BEGIN
          select DISTINCT REGION_CD
                 INTO V_NAME
                from INC_CITY_TO_CITYLEVEL_MAPP
         where REGION_NM = IN_CODE_NO;
   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
        begin
          select DISTINCT CITY_CD
                 INTO V_NAME
                from INC_CITY_TO_CITYLEVEL_MAPP
         where CITY_NM = IN_CODE_NO;
          EXCEPTION
      WHEN NO_DATA_FOUND
      THEN  begin
          select DISTINCT STATE_CD
                 INTO V_NAME
                from INC_CITY_TO_CITYLEVEL_MAPP
         where STATE_NM = IN_CODE_NO;
          EXCEPTION
            WHEN NO_DATA_FOUND
            THEN
              V_NAME := '';
              WHEN OTHERS
          THEN
             RAISE;
             END;
      WHEN OTHERS
      THEN
         RAISE;
   END;
END;
   RETURN v_name;
END GET_CITY_CODE;
/

