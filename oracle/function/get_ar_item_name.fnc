CREATE OR REPLACE FUNCTION "GET_AR_ITEM_NAME" (IN_ITEM_NO IN VARCHAR2,in_language VARCHAR2,in_cpnyId VARCHAR2)
   RETURN VARCHAR2
IS
   v_name   VARCHAR2 (100);

/******************************************************************************
   NAME    :    -- GET_AR_ITEM_NAME
   PURPOSE :    -- 根据ITEM_NO获取对应考勤状态的中文名称
   IMPUT   :    -- IN_ITEM_NO ITEM_NO,  in_language 语言, in_cpnyId 法人
   OUTPUT  :    -- none
   Author  :    -- hj
   CreateDate : -- 2012-3-2
******************************************************************************/

BEGIN
   BEGIN
             SELECT
              S3.CONTENT ITEM_NAME  into v_name
      FROM AR_ITEM_PARAM T,
             AR_DYNAMIC_GROUP AR_GROUP,
             AR_ITEM AI,
             HR_COMPANY CPNY,
             SY_GLOBAL_NAME S3
      WHERE T.GROUP_NO = AR_GROUP.GROUP_NO(+)
        AND T.ITEM_NO = AI.ITEM_NO
        AND T.CPNY_ID = CPNY.CPNY_ID
        AND T.ITEM_NO = S3.NO(+)
        AND S3.LANGUAGE(+) = in_language
        AND T.GROUP_NO = 'constant'
        AND T.ACTIVITY=1
        AND T.CPNY_ID=in_cpnyId
        AND T.ITEM_NO=IN_ITEM_NO;
   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         v_name := '';
      WHEN OTHERS
      THEN
         RAISE;
   END;

   RETURN v_name;
END GET_AR_ITEM_NAME;
/

