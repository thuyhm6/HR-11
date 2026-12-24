CREATE OR REPLACE PACKAGE BODY "PKG_CARD_TYPE_MANAGE" IS
  /************************************************************************
     NAME:       PKG_CARD_TYPE_MANAGE
     PURPOSE:    更新打卡进出门类型
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-3-23    weizhengchen       1. Created this package body.
  /******************************************************************************/

  PROCEDURE AR_MAC_UPDATE_DOOR_TYPE IS
    CURSOR CUR_CPNY IS
      SELECT CPNY_ID FROM HR_COMPANY WHERE ACTIVITY = 1;
  
    VAR_STR VARCHAR2(500) := 'OK';
  BEGIN
    FOR CUR_CPNY_ROW IN CUR_CPNY LOOP
      --更新门卡的考勤日期(昨天)
      EXECUTE IMMEDIATE 'UPDATE AR_MAC_RECORDS_' || CUR_CPNY_ROW.CPNY_ID || ' AR
       SET AR.AR_DATE_STR = TO_CHAR(R_TIME - 1, ''YYYY/MM/DD'')
     WHERE AR.R_TIME >=
           TO_DATE(TO_CHAR(R_TIME - 1, ''YYYY.MM.DD'') || '' 0500'',
                   ''YYYY.MM.DD HH24:MI'')
       AND AR.R_TIME < TO_DATE(TO_CHAR(R_TIME, ''YYYY.MM.DD'') || '' 0500'',
                               ''YYYY.MM.DD HH24:MI'')';
      --更新门卡的考勤日期（今天）
      EXECUTE IMMEDIATE 'UPDATE AR_MAC_RECORDS_' || CUR_CPNY_ROW.CPNY_ID || ' AR
       SET AR.AR_DATE_STR = TO_CHAR(R_TIME, ''YYYY/MM/DD'')
     WHERE AR.R_TIME >= TO_DATE(TO_CHAR(R_TIME, ''YYYY.MM.DD'') || '' 0500'',
                                ''YYYY.MM.DD HH24:MI'')';
    
      --插入ar_shift_change
      EXECUTE IMMEDIATE 'INSERT INTO AR_SHIFT_CHANGE
      (NO,
       PERSON_ID,
       CPNY_ID,
       DATE_STR,
       ACTIVITY,
       CREATE_DATE,
       END_DATE_STR,
       CHANGE_TYPE)
      SELECT AR_SHIFT_CHANGE_SEQ.NEXTVAL,
             AR.PERSON_ID,
             ''' || CUR_CPNY_ROW.CPNY_ID || ''',
             AR_DATE_STR,
             0,
             SYSDATE,
             AR_DATE_STR,
             ''刷卡信息读取''
        FROM AR_MAC_RECORDS_' ||
                        CUR_CPNY_ROW.CPNY_ID || ' AR
       WHERE AR.DOOR_TYPE IS NULL
         AND AR_DATE_STR < TO_CHAR(SYSDATE,''YYYY/MM/DD'')';
    
      --更新前一天的进出门标示为初始状态
      EXECUTE IMMEDIATE 'UPDATE AR_MAC_RECORDS_' || CUR_CPNY_ROW.CPNY_ID || ' AR
       SET AR.DOOR_TYPE = ''0''
     WHERE AR.DOOR_TYPE IS NULL ';
    
      --更新最小的日期为进门卡
      EXECUTE IMMEDIATE 'UPDATE AR_MAC_RECORDS_' || CUR_CPNY_ROW.CPNY_ID || ' AR
       SET AR.DOOR_TYPE = ''IN''
     WHERE (AR.PERSON_ID, AR.R_TIME) IN
           (SELECT PERSON_ID, MIN(R_TIME)
              FROM AR_MAC_RECORDS_' ||
                        CUR_CPNY_ROW.CPNY_ID || ' AR
             WHERE AR.DOOR_TYPE = ''0''
               AND AR_DATE_STR NOT IN (
                   SELECT AR_DATE_STR FROM AR_MAC_RECORDS_' ||
                        CUR_CPNY_ROW.CPNY_ID ||
                        ' WHERE DOOR_TYPE = ''IN''
               )
             GROUP BY PERSON_ID, AR_DATE_STR)';
      --更新最大的日期为出门卡
      EXECUTE IMMEDIATE 'UPDATE AR_MAC_RECORDS_' || CUR_CPNY_ROW.CPNY_ID || ' AR
       SET AR.DOOR_TYPE = ''OUT''
     WHERE (AR.PERSON_ID, AR.R_TIME) IN
           (SELECT PERSON_ID, MAX(R_TIME)
              FROM AR_MAC_RECORDS_' ||
                        CUR_CPNY_ROW.CPNY_ID || ' AR
             WHERE AR.DOOR_TYPE = ''0''
               AND AR_DATE_STR NOT IN (
                   SELECT AR_DATE_STR FROM AR_MAC_RECORDS_' ||
                        CUR_CPNY_ROW.CPNY_ID ||
                        ' WHERE DOOR_TYPE = ''OUT''
               )
             GROUP BY PERSON_ID, AR_DATE_STR)';
    
      --更新今天最小的日期为进门卡
      EXECUTE IMMEDIATE 'UPDATE AR_MAC_RECORDS_' || CUR_CPNY_ROW.CPNY_ID || ' AR
       SET AR.DOOR_TYPE = ''IN''
     WHERE (AR.PERSON_ID, AR.R_TIME) IN
           (SELECT PERSON_ID, MIN(R_TIME)
              FROM AR_MAC_RECORDS_' ||
                        CUR_CPNY_ROW.CPNY_ID || ' AR
             WHERE AR.R_TIME >=
                   TO_DATE(TO_CHAR(SYSDATE, ''YYYY.MM.DD'') || '' 0500'',
                           ''YYYY.MM.DD HH24:MI'')
             GROUP BY PERSON_ID)';
      --重新计算
      AR_DETAIL_CHANGESHIFT_PROC(CUR_CPNY_ROW.CPNY_ID, VAR_STR);
    END LOOP;
    COMMIT;
  END AR_MAC_UPDATE_DOOR_TYPE;

  --手机打卡数据读取
  PROCEDURE PHONE_CARD_READ IS
    CURSOR CUR_CPNY IS
      SELECT CPNY_ID FROM HR_COMPANY WHERE ACTIVITY = 1;
  
    VAR_STR VARCHAR2(500) := 'OK';
  BEGIN
    --把未读取的标记为
    UPDATE INF_PHONE_MAC_RECORDS INF
       SET INF.TRANSFER_FLAG = '0'
     WHERE INF.TRANSFER_FLAG = 'N';
  
    --插入ar_shift_change
    INSERT INTO AR_SHIFT_CHANGE
      (NO,
       PERSON_ID,
       CPNY_ID,
       DATE_STR,
       ACTIVITY,
       CREATE_DATE,
       END_DATE_STR,
       CHANGE_TYPE)
      SELECT AR_SHIFT_CHANGE_SEQ.NEXTVAL,
             HR.PERSON_ID,
             HR.CPNY_ID,
             TO_CHAR(TO_DATE(INF.WORK_DATE, 'YYYYMMDD'), 'YYYY/MM/DD'),
             0,
             SYSDATE,
             TO_CHAR(TO_DATE(INF.WORK_DATE, 'YYYYMMDD'), 'YYYY/MM/DD'),
             '手机刷卡信息读取'
        FROM INF_PHONE_MAC_RECORDS INF, HR_EMPLOYEE HR
       WHERE INF.CARD_NO = HR.PHONE_CARD_NO
         AND INF.TRANSFER_FLAG = '0'
         AND INF.WORK_DATE < TO_CHAR(SYSDATE, 'YYYYMMDD');
  
    FOR CUR_CPNY_ROW IN CUR_CPNY LOOP
    
      EXECUTE IMMEDIATE 'DELETE FROM AR_MAC_RECORDS_' ||
                        CUR_CPNY_ROW.CPNY_ID || '
                        WHERE (CARD_NO,AR_DATE_STR) IN (SELECT 
                        CARD_NO,TO_CHAR(TO_DATE(WORK_DATE,''YYYYMMDD''),''YYYY/MM/DD'')
                       FROM INF_PHONE_MAC_RECORDS INF
                      WHERE INF.TRANSFER_FLAG = ''0'')
                        AND INSERT_BY = ''P''';
      --进门卡
      EXECUTE IMMEDIATE 'INSERT INTO AR_MAC_RECORDS_' ||
                        CUR_CPNY_ROW.CPNY_ID || '
        (RECORD_NO,
         CARD_NO,
         PERSON_ID,
         R_TIME,
         AR_DATE_STR,
         DOOR_TYPE,
         INSERT_BY,
         CREATE_DATE,
         UPDATE_DATE,
         ACTIVITY)
        (SELECT AR_RECORDS_SEQ.NEXTVAL,
                EMPID,
                PERSON_ID,
                TO_DATE(INF.WORK_DATE || INF.WORK_ST_TIME,
                        ''YYYYMMDDHH24:MI''),
                TO_CHAR(TO_DATE(INF.WORK_DATE,''YYYYMMDD''),''YYYY/MM/DD''),
                ''IN'',
                ''P'',
                SYSDATE,
                SYSDATE,
                1
           FROM INF_PHONE_MAC_RECORDS INF, HR_EMPLOYEE HR
          WHERE INF.CARD_NO = HR.PHONE_CARD_NO
            AND INF.WORK_ST_TIME IS NOT NULL
            AND INF.TRANSFER_FLAG = ''0'')';
      --出门卡
      EXECUTE IMMEDIATE 'INSERT INTO AR_MAC_RECORDS_' ||
                        CUR_CPNY_ROW.CPNY_ID || '
        (RECORD_NO,
         CARD_NO,
         PERSON_ID,
         R_TIME,
         AR_DATE_STR,
         DOOR_TYPE,
         INSERT_BY,
         CREATE_DATE,
         UPDATE_DATE,
         ACTIVITY)
        (SELECT AR_RECORDS_SEQ.NEXTVAL,
                EMPID,
                PERSON_ID,
                TO_DATE(INF.WORK_DATE || INF.WORK_ED_TIME,
                        ''YYYYMMDDHH24:MI''),
                TO_CHAR(TO_DATE(INF.WORK_DATE,''YYYYMMDD''),''YYYY/MM/DD''),
                ''OUT'',
                ''P'',
                SYSDATE,
                SYSDATE,
                1
           FROM INF_PHONE_MAC_RECORDS INF, HR_EMPLOYEE HR
          WHERE INF.CARD_NO = HR.PHONE_CARD_NO
            AND INF.WORK_ED_TIME IS NOT NULL
            AND INF.TRANSFER_FLAG = ''0'')';
    
      --重新计算
      AR_DETAIL_CHANGESHIFT_PROC(CUR_CPNY_ROW.CPNY_ID, VAR_STR);
    END LOOP;
    --处理完标记为已读取
    UPDATE INF_PHONE_MAC_RECORDS INF
       SET INF.TRANSFER_FLAG = 'Y'
     WHERE INF.TRANSFER_FLAG = '0';
  
    COMMIT;
  END PHONE_CARD_READ;
END PKG_CARD_TYPE_MANAGE;
/

