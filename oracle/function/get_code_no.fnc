CREATE OR REPLACE FUNCTION "GET_CODE_NO"(IN_CODE_NAME   IN VARCHAR2,
                                         IN_PARENT_CODE VARCHAR2,
                                         IN_CPNY_ID     VARCHAR2,
                                         IN_TYPE        VARCHAR2)
  RETURN VARCHAR2 IS
  V_NO VARCHAR2(50);

  /******************************************************************************
     NAME    :    -- GET_CODE_NO
     PURPOSE :    -- 根据名称和父节点id获取code no
     OUTPUT  :    -- none
     Author  :    -- system
     CreateDate : -- 2015-10-19 14:57:33
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
  ******************************************************************************/

BEGIN
  BEGIN
    --名称为空，返回空
    IF IN_CODE_NAME IS NULL THEN
      V_NO := '';
    ELSE
      --代码
      IF IN_TYPE = 'CODE' THEN
        SELECT A.CODE_NO
          INTO V_NO
          FROM SY_CODE A, SY_GLOBAL_NAME B, SY_CODE_PARAM C
         WHERE A.CODE_NO = B.NO
           AND A.CODE_NO = C.CODE_NO
           AND C.CPNY_ID = IN_CPNY_ID
           AND B.CONTENT = IN_CODE_NAME
           AND A.PARENT_CODE_NO = IN_PARENT_CODE
           AND ROWNUM < 2;
      ELSIF IN_TYPE = 'SON_CODE' THEN
        SELECT A.CODE_NO
          INTO V_NO
          FROM SY_CODE A, SY_GLOBAL_NAME B, SY_CODE_PARAM C
         WHERE A.CODE_NO = B.NO
           AND A.CODE_NO = C.CODE_NO
           AND C.CPNY_ID = IN_CPNY_ID
           AND B.CONTENT = IN_CODE_NAME
           AND A.PARENT_CODE_NO IN
               (SELECT CODE_NO
                  FROM SY_CODE
                 WHERE PARENT_CODE_NO = IN_PARENT_CODE)
           AND ROWNUM < 2;
      ELSIF IN_TYPE = 'DEPT' THEN
        SELECT A.DEPTNO
          INTO V_NO
          FROM HR_DEPARTMENT A
         WHERE A.CPNY_ID = IN_CPNY_ID
           AND (A.ORG_NAME_VI = IN_CODE_NAME OR A.ORG_NAME_LOCAL = IN_CODE_NAME)
           AND ROWNUM < 2;
      ELSIF IN_TYPE = 'WORK_AREA' THEN
        SELECT A.CODE_NO
          INTO V_NO
          FROM ORG_WORK_AREA A
         WHERE A.CPNY_ID = IN_CPNY_ID
           AND A.CODE_NAME = IN_CODE_NAME
           AND A.ACTIVITY = 14013912
           AND ROWNUM < 2;
      ELSIF IN_TYPE = 'COST_CENTER' THEN
        SELECT A.CODE_NO
          INTO V_NO
          FROM ORG_COST_CENTER A
         WHERE A.CPNY_ID = IN_CPNY_ID
           AND (A.CODE_NAME = IN_CODE_NAME OR A.CODE_ENG_NAME = IN_CODE_NAME OR CODE_VIETNAMESE_NAME = IN_CODE_NAME)
           AND A.ACTIVITY = 14013912
           AND ROWNUM < 2;
      ELSIF IN_TYPE = 'EVS_FORMULA' THEN
        SELECT A.SEQ
          INTO V_NO
          FROM EVS_FORMULA A
         WHERE A.CPNY_ID = IN_CPNY_ID
           AND A.CODE_NAME = IN_CODE_NAME
           AND A.ACTIVITY = 1
           AND ROWNUM < 2;
      ELSIF IN_TYPE = 'EVS_PARAM' THEN
        SELECT A.CODE_NO
          INTO V_NO
          FROM EVS_PARAM A
         WHERE A.RESUME_SEQ = IN_PARENT_CODE
           AND A.PARAM_TYPE = IN_CPNY_ID
           AND A.CODE_NAME = IN_CODE_NAME
           AND A.ACTIVITY = 1
           AND ROWNUM < 2;
      ELSIF IN_TYPE = 'EVS_ITEM' THEN
        SELECT A.ITEM_CODE
          INTO V_NO
          FROM EVS_ITEM A
         WHERE A.RESUME_SEQ = IN_PARENT_CODE
           AND A.ITEM_NAME = IN_CODE_NAME
           AND A.ACTIVITY = 1
           AND ROWNUM < 2;
      ELSIF IN_TYPE = 'AR_ITEM' THEN
        SELECT MAX(ITEM_NO)
          INTO V_NO
          FROM AR_SHOP_SHIFT_ITEM A
         WHERE A.CPNY_ID = IN_CPNY_ID
           AND A.ITEM_NAME = IN_CODE_NAME
           AND ROWNUM < 2;
        IF V_NO IS NULL THEN
          SELECT MAX(ITEM_NO)
            INTO V_NO
            FROM AR_ITEM A
           WHERE A.SHORT_NAME = IN_CODE_NAME
             AND ROWNUM < 2;
        END IF;
      ELSIF IN_TYPE = 'AR_ITEM_NAME' THEN
        SELECT MAX(ITEM_NAME)
          INTO V_NO
          FROM AR_SHOP_SHIFT_ITEM A
         WHERE A.CPNY_ID = IN_CPNY_ID
           AND A.ITEM_NO = IN_CODE_NAME
           AND ROWNUM < 2;
        IF V_NO IS NULL THEN
          SELECT MAX(SHORT_NAME)
            INTO V_NO
            FROM AR_ITEM A
           WHERE A.ITEM_NO = IN_CODE_NAME
             AND ROWNUM < 2;
        END IF;
      ELSIF IN_TYPE = 'MAIN_BUSINESS' THEN
        SELECT A.CODE_NO
          INTO V_NO
          FROM SY_CODE A, SY_GLOBAL_NAME B, SY_CODE_PARAM C
         WHERE A.CODE_NO = B.NO
           AND A.CODE_NO = C.CODE_NO
           AND C.CPNY_ID = IN_CPNY_ID
           AND (A.DESCRIPTION || '-&gt;' || B.CONTENT = IN_CODE_NAME OR
               B.CONTENT = IN_CODE_NAME)
           AND A.PARENT_CODE_NO = IN_PARENT_CODE
           AND ROWNUM < 2;
      ELSIF IN_TYPE = 'SHIFT' THEN
        SELECT SHIFT_NO
          INTO V_NO
          FROM AR_SHIFT010
         WHERE CPNY_ID = IN_CPNY_ID
           AND (GET_GLOBAL_NAME(SHIFT_NO, 'vi') = IN_CODE_NAME
                         OR GET_GLOBAL_NAME(SHIFT_NO, 'zh') = IN_CODE_NAME)
           AND ROWNUM < 2;
      END IF;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_NO := '';
    WHEN OTHERS THEN
      RAISE;
  END;

  RETURN V_NO;
END GET_CODE_NO;
/

