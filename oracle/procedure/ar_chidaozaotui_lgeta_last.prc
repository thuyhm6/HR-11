CREATE OR REPLACE PROCEDURE "AR_CHIDAOZAOTUI_LGETA_LAST" (IN_PERSON_ID    VARCHAR2,
                                                        IN_AR_DATE_STR  VARCHAR2,
                                                        IN_AR_MONTH_STR VARCHAR2,
                                                        IN_DATETYPE     VARCHAR2,
                                                        IN_SHIFTNO      VARCHAR2)
  AUTHID CURRENT_USER IS
  VAR_COUNT INT; --记数

  /******************************************************************************
     NAME    :    -- AR_CHIDAOZAOTUI_LGETA_CAL   (只适用于TA 法人)
     PURPOSE :    -- 考勤明细数据 迟到早退由DAS系统传过来
                     表ATT_LGETA_ATT_INFO 每天更新 明细数据 以DAS为准 去除（CHR为辅）
     IMPUT   :    -- IN_PERSON_ID 员工号, IN_AR_DATE_STR 考勤日期,
                     IN_AR_MONTH_STR 考勤月, IN_DATETYPE 日期类型 ,IN_SHIFTNO 班次号
     Author  :    -- roby
     CreateDate : --
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

  ******************************************************************************/
BEGIN
     DELETE  FROM AR_DETAIL_LASTMONTH_TEMP P
         WHERE P.PERSON_ID = IN_PERSON_ID
         AND P.AR_DATE_STR = IN_AR_DATE_STR
         AND P.Item_No IN ( '141441','141442');  ----删除chr计算的迟到早退 插入das生成的迟到早退

  SELECT COUNT(T.EMPNO) INTO VAR_COUNT FROM ATT_LGETA_ATT_INFO T
           WHERE T.SUBSD_CD = 'LGETA'
					   AND T.ATT_DATE =
                 TO_CHAR(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'), 'YYYYMMDD')
             AND T.EMPNO = (SELECT HR.EMPID
                              FROM HR_EMPLOYEE HR
                             WHERE HR.PERSON_ID = IN_PERSON_ID )
             AND T.ATT_TP IN
                 ('ZAB1', 'ZAB2', 'ZAB3', 'ZAC1', 'ZAC2', 'ZAC3')
             AND IN_SHIFTNO NOT IN ('217887','219627') ;  ---‘不包括天津的休息班次’

 IF VAR_COUNT > 0 THEN


   INSERT INTO AR_DETAIL_LASTMONTH_TEMP(NO,
                        PERSON_ID,
                        ITEM_NO,
                        FROM_TIME,
                        TO_TIME,
                        SHIFT_NO,
                        AR_DATE_STR,
                        AR_MONTH_STR,
                        QUANTITY,
                        LOCK_YN,
                        DATE_TYPE,
                        CREATE_DATE,
                        UNIT,
                        ITEM_TYPE)
    SELECT AR_DETAIL_LASTMONTH_TEMP_SEQ.NEXTVAL,
           IN_PERSON_ID,
           (CASE
             WHEN T.ATT_TP IN ('ZAB1', 'ZAB2', 'ZAB3') THEN
              '141441'
             WHEN T.ATT_TP IN ('ZAC1', 'ZAC2', 'ZAC3') THEN
              '141442'
             ELSE
              '0'
           END) ITEM_NO,
           NULL,
           NULL,
           IN_SHIFTNO,
           IN_AR_DATE_STR,
           IN_AR_MONTH_STR,
           (CASE
             WHEN T.ATT_TP = 'ZAB1' THEN
              '20'
             WHEN T.ATT_TP = 'ZAB2' THEN
              '60'
             WHEN T.ATT_TP = 'ZAB3' THEN
              '150'
             WHEN T.ATT_TP = 'ZAC1' THEN
              '60'
             WHEN T.ATT_TP = 'ZAC2' THEN
              '300'
             WHEN T.ATT_TP = 'ZAC3' THEN
              '420'
             ELSE
              '0'
           END) QUANTITY,
           'N',
           IN_DATETYPE,
           SYSDATE,
           'MINUTE',
           3
            FROM ATT_LGETA_ATT_INFO T
           WHERE T.SUBSD_CD = 'LGETA'
					   AND T.ATT_DATE =
                 TO_CHAR(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'), 'YYYYMMDD')
             AND T.EMPNO = (SELECT HR.EMPID
                              FROM HR_EMPLOYEE HR
                             WHERE HR.PERSON_ID = IN_PERSON_ID)
             AND T.ATT_TP IN
                 ('ZAB1', 'ZAB2', 'ZAB3', 'ZAC1', 'ZAC2', 'ZAC3');

  END IF;
END;
/

