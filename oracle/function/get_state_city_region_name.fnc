CREATE OR REPLACE FUNCTION "GET_STATE_CITY_REGION_NAME" (IN_CODE_NO IN VARCHAR2,
                                                        IN_FLAG    IN VARCHAR2)
  RETURN VARCHAR2 IS
  V_NAME VARCHAR2(50);

  /******************************************************************************
     NAME    :    -- GET_STATE_CITY_REGION_NAME
     PURPOSE :    -- 依据CODE 获取name
     Author  :    -- LIULIWEI
     CreateDate : -- 2014-08-13
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
  ******************************************************************************/

BEGIN

  IF IN_FLAG = 'STATE' THEN
    BEGIN
      SELECT DISTINCT STATE_NM
        INTO V_NAME
        FROM INC_CITY_TO_CITYLEVEL_MAPP
       WHERE STATE_CD = IN_CODE_NO;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE;
    END;
  ELSIF IN_FLAG = 'CITY' THEN
    BEGIN
      SELECT DISTINCT CITY_NM
        INTO V_NAME
        FROM INC_CITY_TO_CITYLEVEL_MAPP
       WHERE CITY_CD = IN_CODE_NO;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE;
    END;
  ELSIF IN_FLAG = 'REGION' THEN
    BEGIN
      SELECT DISTINCT REGION_NM
        INTO V_NAME
        FROM INC_CITY_TO_CITYLEVEL_MAPP
       WHERE REGION_CD = IN_CODE_NO;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE;
    END;
  END IF;

  RETURN v_name;
END GET_STATE_CITY_REGION_NAME;
/

