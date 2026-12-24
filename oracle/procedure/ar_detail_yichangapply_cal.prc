CREATE OR REPLACE PROCEDURE "AR_DETAIL_YICHANGAPPLY_CAL" (  IN_PERSON_ID   VARCHAR2,
                                                       IN_AR_DATE_STR VARCHAR2)

AUTHID CURRENT_USER IS


  /******************************************************************************
     NAME    :    -- AR_DETAIL_YICHANGAPPLY_CAL
     PURPOSE :    -- 考勤异常申请计算
     NOTES:
     IMPUT   :    -- IN_PERSON_ID 员工号, IN_AR_DATE_STR 考勤日期,
     Author  :    -- roby
     CreateDate : -- 2014-8-13 13:38:08
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

  ******************************************************************************/
  /*

    VAR_FINAL_ITEM_NORMAL        INT := 141439; -- 常量，"正常出勤"的考勤项目号 16381
    VAR_FINAL_ITEM_ABSENT        INT := 141443; -- 常量，"旷工"的考勤项目号 16385
    VAR_FINAL_ITEM_HOLIDAY       INT := 141440; -- 常量，"休息"的考勤项目号 16382
    VAR_FINAL_ITEM_TARDINESS     INT := 141441; -- 常量，"迟到"的考勤项目号 16383
    VAR_FINAL_ITEM_TRUANCY       INT := 141442; -- 常量，"早退"的考勤项目号 16384


  */
  CURSOR CUR_DATA IS
      SELECT A.ITEM_NO, A.AR_DATE_STR, A.PERSON_ID, A.FROM_TIME, A.TO_TIME
          FROM ESS_CARD_APPLY_TB A
         WHERE BATCH_YN = 'N'
           AND AFFIRM_FLAG = 1
           AND A.AR_DATE_STR =
               TO_CHAR(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'), 'YYYY/MM/DD')
           AND A.PERSON_ID = IN_PERSON_ID
        UNION ALL
        SELECT T.ITEM_NO, T.AR_DATE_STR, T.PERSON_ID, T.FROM_TIME, T.TO_TIME
          FROM ESS_CARD_APPLY_TB A, ESS_CARD_APPLY_TB_BATCH T
         WHERE A.APPLY_NO = T.BATCH_APPLY_NO
           AND A.BATCH_YN = 'Y'
           AND AFFIRM_FLAG = 1
           AND T.AR_DATE_STR =
               TO_CHAR(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'), 'YYYY/MM/DD')
           AND T.PERSON_ID = IN_PERSON_ID ;

 /*   SELECT T.ITEM_NO, T.AR_DATE_STR, T.PERSON_ID, T.FROM_TIME, T.TO_TIME
      FROM ESS_CARD_APPLY_TB T
     WHERE T.ACTIVITY = 1
       AND T.AR_DATE_STR =
           TO_CHAR(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'), 'YYYY/MM/DD')
       AND T.PERSON_ID = IN_PERSON_ID;
  */
BEGIN

  FOR DATE_ROW IN CUR_DATA LOOP
    BEGIN
      IF DATE_ROW.ITEM_NO = '141443' THEN
        ----旷工  更新旷工为正常出勤

        UPDATE AR_DETAIL_TEMP P
           SET P.ITEM_NO = '141439'
         WHERE P.PERSON_ID = DATE_ROW.PERSON_ID
           AND P.AR_DATE_STR  = DATE_ROW.AR_DATE_STR
         --  AND ( P.FROM_TIME IS NULL OR P.FROM_TIME= DATE_ROW.FROM_TIME )
          -- AND ( P.TO_TIME IS NULL OR P.TO_TIME= DATE_ROW.TO_TIME )
           AND P.ITEM_NO = '141443';

     elsIF DATE_ROW.ITEM_NO = '141439' THEN
        ----正常出勤  正常出勤 更新为旷工

        UPDATE AR_DETAIL_TEMP P
           SET P.ITEM_NO = '141443'
         WHERE P.PERSON_ID = DATE_ROW.PERSON_ID
           AND P.AR_DATE_STR  = DATE_ROW.AR_DATE_STR
         --  AND ( P.FROM_TIME IS NULL OR P.FROM_TIME= DATE_ROW.FROM_TIME )
         --  AND ( P.TO_TIME IS NULL OR P.TO_TIME= DATE_ROW.TO_TIME )
           AND P.ITEM_NO = '141439';
      ELSE
        ---迟到 和 早退   删除
        DELETE FROM  AR_DETAIL_TEMP P
           WHERE P.PERSON_ID = DATE_ROW.PERSON_ID
           AND P.AR_DATE_STR = DATE_ROW.AR_DATE_STR
         --  AND P.FROM_TIME = DATE_ROW.FROM_TIME
         --  AND P.TO_TIME = DATE_ROW.TO_TIME
           AND P.ITEM_NO = DATE_ROW.ITEM_NO
           ;
      END IF;

    END;

  END LOOP;

END;
/

