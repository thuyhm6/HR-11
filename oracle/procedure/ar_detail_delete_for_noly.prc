CREATE OR REPLACE PROCEDURE "AR_DETAIL_DELETE_FOR_NOLY" (IN_FROM_DATE VARCHAR2,
                                                  IN_TO_DATE VARCHAR2,
                                                  IN_CPNY_ID  VARCHAR2)
-----------加班中点击搜索删除默认时间段内所有人，有加班或者倒休，还存在加班时长为0的空数据
AUTHID CURRENT_USER IS
  V_APP_NUM  NUMBER := 0;
  V_IS_EXIST_APP_NUM  NUMBER := 0;
  NO_PERMIT EXCEPTION;
-- 定义开始日期到结束日期间的员工游标
 CURSOR CUR_PERSON_ID IS
    SELECT  ESS.PERSON_ID
      FROM AR_DETAIL_TSTO_APPLY ESS
       WHERE ESS.AR_DATE_STR BETWEEN  IN_FROM_DATE AND  IN_TO_DATE
       AND   ESS.ITEM_NO IN ('141444','141445','141446','141452')
       AND   ESS.DELETE_FLAG = 1
       AND   ESS.NULL_FLAG =1
     GROUP BY ESS.PERSON_ID;
     --考勤日期游标
 CURSOR CUR_AR_DATE_STR IS
    SELECT ESS.AR_DATE_STR
      FROM AR_DETAIL_TSTO_APPLY ESS
       WHERE ESS.AR_DATE_STR BETWEEN  IN_FROM_DATE AND  IN_TO_DATE
       AND   ESS.ITEM_NO IN ('141444','141445','141446','141452')
       AND   ESS.DELETE_FLAG = 1
       AND   ESS.NULL_FLAG =1
     GROUP BY ESS.AR_DATE_STR
     ORDER BY ESS.AR_DATE_STR;

BEGIN
   EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
     FOR DATE_ROW IN CUR_AR_DATE_STR LOOP
      BEGIN
          FOR PER_ROW IN CUR_PERSON_ID LOOP
            BEGIN
              --首先看是否存在时长不为0 的数据
              SELECT COUNT(1) INTO V_IS_EXIST_APP_NUM FROM AR_DETAIL_TSTO_APPLY A
                 WHERE A.PERSON_ID=PER_ROW.PERSON_ID
                 AND   A.AR_DATE_STR = DATE_ROW.AR_DATE_STR
                 AND   A.DELETE_FLAG=1
                 AND   A.NULL_FLAG=1
                 AND   A.QUANTITY > 0
               --  AND   A.DATE_TYPE <> '1440'
                 AND   A.ITEM_NO IN ('141444','141445','141446','141452');
               --时长为0的数据
              SELECT COUNT(1) INTO V_APP_NUM FROM AR_DETAIL_TSTO_APPLY A
                 WHERE A.PERSON_ID=PER_ROW.PERSON_ID
                 AND   A.AR_DATE_STR = DATE_ROW.AR_DATE_STR
                 AND   A.DELETE_FLAG=1
                 AND   A.NULL_FLAG=1
                 AND   A.QUANTITY =0
                -- AND   A.DATE_TYPE <> '1440'
                 AND   A.ITEM_NO IN ('141444','141445','141446','141452');

                  IF V_IS_EXIST_APP_NUM >0  THEN
                    --说明有多余的加班数据删除
                      IF V_APP_NUM >0  THEN
                         DELETE AR_DETAIL_TSTO_APPLY AA WHERE AA.PK_NO IN (
                          SELECT A.PK_NO FROM AR_DETAIL_TSTO_APPLY A
                           WHERE A.PERSON_ID=PER_ROW.PERSON_ID
                           AND   A.AR_DATE_STR = DATE_ROW.AR_DATE_STR
                           AND   A.DELETE_FLAG=1
                           AND   A.NULL_FLAG=1
                           AND   A.QUANTITY =0
                          -- AND   A.DATE_TYPE <> '1440'
                           AND   A.ITEM_NO IN ('141444','141445','141446','141452')
                         );
                      END IF;
                  END IF;
             END;
           END LOOP;
      END ;
    END LOOP;
    COMMIT;
   EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

