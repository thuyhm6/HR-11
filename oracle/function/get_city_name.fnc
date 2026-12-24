CREATE OR REPLACE FUNCTION "GET_CITY_NAME" (IN_CODE_NO IN VARCHAR2)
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
      /*select DISTINCT CITY_NM
      INTO V_NAME
        from INC_CITY_TO_CITYLEVEL_MAPP
        where city_CD = IN_CODE_NO;
   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
        begin
          select DISTINCT REGION_NM
                 INTO V_NAME
                from INC_CITY_TO_CITYLEVEL_MAPP
         where REGION_CD = IN_CODE_NO;
          EXCEPTION
            WHEN NO_DATA_FOUND
            THEN
              V_NAME := IN_CODE_NO;
              WHEN OTHERS
          THEN
             RAISE;
             END;
      WHEN OTHERS
      THEN
         RAISE;*/
         v_name := '' ;
   END;

   RETURN v_name;
END GET_CITY_NAME;
/

