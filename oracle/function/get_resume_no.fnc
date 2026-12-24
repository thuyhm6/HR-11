CREATE OR REPLACE FUNCTION "GET_RESUME_NO"(V_CPNY_ID IN VARCHAR,
                                           V_TYPE    IN VARCHAR)
  RETURN VARCHAR2 IS
  OUT_RESUME_NO VARCHAR2(20);
  /******************************************************************************
     NAME    :    -- GET_RESUME_NO
     PURPOSE :    -- 获取员工序号
     IMPUT   :    -- V_CPNY_ID  法人 ，V_TYPE 类型  O：组织概要  A：发令概要
     OUTPUT  :    -- none
     Author  :    -- system
     CreateDate : -- 2015-9-28 14:57:33
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
  ******************************************************************************/
BEGIN
  BEGIN
    --组织改编概要
    IF V_TYPE = 'O' THEN
      SELECT TO_CHAR(SYSDATE, 'YYYYMMDD') ||
             TRIM(TO_CHAR(TO_NUMBER(SUBSTR(NVL(MAX(NO), '20150101000'),
                                           9,
                                           2)) + 1,
                          '00')) NO
        INTO OUT_RESUME_NO
        FROM ORG_RESUME_INFO
       WHERE CPNY_ID = V_CPNY_ID
         AND SUBSTR(NO, 1, 8) = TO_CHAR(SYSDATE, 'YYYYMMDD');
      --人事发令
    ELSE
      SELECT TO_CHAR(SYSDATE, 'YYYYMMDD') ||
             TRIM(TO_CHAR(TO_NUMBER(SUBSTR(NVL(MAX(REGISTER_CODE),
                                               'HA20150101000'),
                                           11,
                                           2)) + 1,
                          '00')) NO
        INTO OUT_RESUME_NO
        FROM HR_RECRUIT_REGISTER_INFO
       WHERE CPNY_ID = V_CPNY_ID
         AND SUBSTR(REGISTER_CODE, 1, 10) =
             'HA' || TO_CHAR(SYSDATE, 'YYYYMMDD');
    END IF;
  
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      SELECT TO_CHAR(SYSDATE, 'YYYYMMDD') || '01'
        INTO OUT_RESUME_NO
        FROM DUAL;
  END;

  RETURN OUT_RESUME_NO;
END GET_RESUME_NO;
/

