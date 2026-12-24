CREATE OR REPLACE FUNCTION "GET_ITEM_TYPE" (CODE_NO_IN NUMBER,
                                         CODE_ID_IN VARCHAR2)
  RETURN VARCHAR2 IS
  ITEM_NAME VARCHAR2(20) := '';
BEGIN
  SELECT PROJECT_TYPE
    INTO ITEM_NAME
    FROM (SELECT '基础项目' PROJECT_TYPE, T.ITEM_NO, T.ITEM_ID, T.ACTIVITY
            FROM PA_BASIC_ITEM T
           WHERE T.ACTIVITY IN (1, 11)
          UNION ALL
          SELECT '输入项目' PROJECT_TYPE,
                 P.PARAM_ITEM_NO ITEM_NO,
                 P.PARAM_ITEM_ID ITEM_ID,
                 P.ACTIVITY
            FROM PA_PARAM_ITEM P
           WHERE P.ACTIVITY IN (1, 11)
          UNION ALL
          SELECT '计算项目' PROJECT_TYPE,
                 PA.ITEM_NO,
                 PA.ITEM_ID,
                 PA.ACTIVITY
            FROM PA_ITEM PA
           WHERE PA.ACTIVITY IN (1, 11)) A
   WHERE A.ITEM_NO = CODE_NO_IN
     AND A.ITEM_ID = CODE_ID_IN;
  RETURN ITEM_NAME;
END GET_ITEM_TYPE;
/

