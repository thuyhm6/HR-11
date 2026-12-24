CREATE OR REPLACE PACKAGE BODY "PKG_AFFIRM_EMAIL" IS
  /******************************************************************************
     NAME:       PKG_AFFIRM_EMAIL
     PURPOSE:    审批相关处理
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-11-21    weizhengchen       1. Created this package body.
  /******************************************************************************/
  procedure PR_AFFIRM_EXECUTE(V_APPLY_NO       IN VARCHAR2,
                              V_APPLY_TYPE     IN VARCHAR2,
                              V_APPLY_FLAG     IN VARCHAR2,
                              V_AFFIRM_FLAG    IN VARCHAR2,
                              V_AFFIRM_CONTENT IN VARCHAR2,
                              V_ADMIN_ID       IN VARCHAR2,
                              V_ADMIN_IP       IN VARCHAR2,
                              V_AFFIRM_LEVEL   IN VARCHAR2,
                              V_RET            IN OUT VARCHAR2) is
    V_FINISH_FLAG NUMBER := 1;
    V_CPNY_ID VARCHAR(20);
    V_LEAVE_FROM_TIME DATE;
    V_LEAVE_TO_TIME   DATE;
    V_PERSON_ID       VARCHAR2(20);
    V_PERSON_IP       VARCHAR2(30);
    V_LEAVE_TYPE_CODE  VARCHAR2(20);
    V_COUNT NUMBER := 0;
    V_LEAVE_REASON   VARCHAR2(200);
    --定义导入数据游标
    CURSOR BATCH_AFFIRM_INFO IS
      SELECT T.SEQ,
             T.AFFIRM_TYPE,
             T.APPLY_NO,
             T.APPLY_TYPE,
             T.APPLY_PERSON_ID,
             T.AFFIRM_PERSON_ID,
             T.TITLE,
             T.AFFIRM_LEVEL,
             T.AFFIRM_FLAG,
             T.AFFIRM_URL,
             T.ACTIVITY,
             T.APPLY_TYPE_CODE,
             T.APPLY_AFFIRM_FLAG
        FROM SY_AFFIRM_EMAIL T
       WHERE T.APPLY_NO = V_APPLY_NO
         AND T.APPLY_TYPE = V_APPLY_TYPE
         AND T.APPLY_FLAG = V_APPLY_FLAG
         AND T.AFFIRM_LEVEL >= V_AFFIRM_LEVEL
       ORDER BY TO_NUMBER(T.AFFIRM_LEVEL);
  BEGIN
    V_RET := 'OK';
    FOR AFFIRM_INFO_ROW IN BATCH_AFFIRM_INFO LOOP
      IF AFFIRM_INFO_ROW.AFFIRM_LEVEL = V_AFFIRM_LEVEL THEN
        UPDATE SY_AFFIRM_EMAIL SY
           SET SY.AFFIRM_FLAG    = V_AFFIRM_FLAG,
               SY.AFFIRM_CONTENT = V_AFFIRM_CONTENT,
               SY.ACTIVITY       = 1,
               AFFIRM_DATE       = SYSDATE,
               UPDATED_BY        = V_ADMIN_ID,
               UPDATED_IP        = V_ADMIN_IP
         WHERE SY.SEQ = AFFIRM_INFO_ROW.SEQ;
        --如果是否决，直接结束 (加班只需一人审批情况)
        --2018/10/08 HTSV要求加班审批也要按照流程来审批
        --IF V_AFFIRM_FLAG = 2 OR AFFIRM_INFO_ROW.APPLY_TYPE_CODE = '31' THEN
        IF V_AFFIRM_FLAG = 2 THEN
          EXIT;
        END IF;
      ELSE
        IF AFFIRM_INFO_ROW.AFFIRM_TYPE = '3' THEN
          UPDATE SY_AFFIRM_EMAIL SY
             SET SY.ACTIVITY    = 1,
                 SY.AFFIRM_FLAG = 1,
                 AFFIRM_DATE    = SYSDATE,
                 UPDATED_BY     = V_ADMIN_ID,
                 UPDATED_IP     = V_ADMIN_IP
           WHERE SY.SEQ = AFFIRM_INFO_ROW.SEQ;
        ELSE
          UPDATE SY_AFFIRM_EMAIL SY
             SET SY.ACTIVITY = 0, SY.SEND_FLAG = 0
           WHERE SY.SEQ = AFFIRM_INFO_ROW.SEQ;
          --寻找到下一个审批者，表示审批还没完成
          V_FINISH_FLAG := 0;
        END IF;
      END IF;
      IF V_FINISH_FLAG = 0 THEN
        EXIT;
      END IF;
    END LOOP;
  
    --结束更新标示
    IF V_FINISH_FLAG = 1 THEN
      --发送邮件
      UPDATE SY_AFFIRM_EMAIL T
         SET T.SEND_FLAG   = 3,
             T.EMAIL_TITLE = '【Approval notice（' ||
                             DECODE(V_AFFIRM_FLAG, 1, 'Agreed', 'veto') || -- 通过否决 
                             '）】【CHR】' || T.TITLE,
             T.ACTIVITY    = 1,
             T.AFFIRM_FLAG = 1,
             T.AFFIRM_DATE = DECODE(AFFIRM_TYPE, 3, SYSDATE, AFFIRM_DATE),
             T.UPDATED_BY  = V_ADMIN_ID,
             T.UPDATED_IP  = V_ADMIN_IP
       WHERE T.APPLY_NO = V_APPLY_NO
         AND T.APPLY_TYPE = V_APPLY_TYPE
         AND T.APPLY_FLAG = V_APPLY_FLAG
         AND T.AFFIRM_TYPE IN (3, 4);
         
         /*加班审批通过即为已确认*/
         IF V_APPLY_TYPE IN ('32','33','34') AND V_AFFIRM_FLAG = 1 THEN
           PR_OT_CONFIRM(V_APPLY_NO,1,V_ADMIN_ID,V_ADMIN_IP,V_RET);
         END IF;
         IF V_APPLY_TYPE = '22' AND V_AFFIRM_FLAG = 1 THEN 
           UPDATE HR_PERSONAL_INFO
           SET MARITAL_STATUS_CODE = '1710'
           WHERE PERSON_ID = (SELECT PERSON_ID FROM ess_leave_apply_tb WHERE APPLY_NO = V_APPLY_NO);
           END IF;
         --2017/11/1 注释原因:HTSV考勤异常需人事确认
         --考勤异常执行
         /*IF  V_APPLY_TYPE IN ('14015448','141441','141442','141443') THEN
           SELECT CPNY_ID
             INTO V_CPNY_ID
             FROM ESS_CARD_APPLY_TB
            WHERE APPLY_NO = V_APPLY_NO
              AND SEQ = (SELECT MAX(SEQ)
                           FROM ESS_CARD_APPLY_TB
                          WHERE APPLY_NO = V_APPLY_NO);
           PR_ATTENDANCEEX_CONFIRM(V_APPLY_NO,'1',V_ADMIN_ID,V_ADMIN_IP,V_CPNY_ID,V_RET);
         END IF;*/
         
         --2017/11/1 注释原因:HTSV出差申请需人事确认
         --HTSV 出差
          /*IF  V_APPLY_TYPE IN ('124851')  THEN
           SELECT CPNY_ID INTO V_CPNY_ID FROM ESS_LEAVE_APPLY_TB WHERE APPLY_NO = V_APPLY_NO;
           
           IF V_CPNY_ID = 'HTSV' THEN
             PR_LEAVE_CONFIRM(V_APPLY_NO,'1',V_ADMIN_ID,V_ADMIN_IP,V_RET);
           END IF;
         END IF;*/
         
         
    END IF;
    --更新最终结算日
    UPDATE SY_AFFIRM_EMAIL SY
       SET UPDATE_DATE = SYSDATE
     WHERE SY.APPLY_NO = V_APPLY_NO
       AND SY.APPLY_TYPE = V_APPLY_TYPE
       AND SY.APPLY_FLAG = V_APPLY_FLAG;
  
    --更新审批者状态
    UPDATE SY_AFFIRM_EMAIL SY
       SET SY.APPLY_AFFIRM_FLAG = DECODE(V_FINISH_FLAG,
                                         1,
                                         DECODE(V_AFFIRM_FLAG,
                                                '1',
                                                '14014308',
                                                '2',
                                                '14014309'),
                                         '14014307')
     WHERE SY.APPLY_NO = V_APPLY_NO
       AND SY.APPLY_TYPE = V_APPLY_TYPE
       AND SY.APPLY_FLAG = V_APPLY_FLAG;
    --加班
    UPDATE ESS_APPLY_OT OT
       SET OT.AFFIRM_FLAG = DECODE(V_FINISH_FLAG,
                                   1,
                                   DECODE(V_AFFIRM_FLAG,
                                          '1',
                                          '14014308',
                                          '2',
                                          '14014309'),
                                   '14014307')
     WHERE OT.APPLY_NO = V_APPLY_NO;
    --考勤
    UPDATE ESS_LEAVE_APPLY_TB OT
       SET OT.AFFIRM_FLAG = DECODE(V_FINISH_FLAG,
                                   1,
                                   DECODE(V_AFFIRM_FLAG,
                                          '1',
                                          '14014308',
                                          '2',
                                          '14014309'),
                                   '14014307')
     WHERE OT.APPLY_NO = V_APPLY_NO;
    --考勤异常
    UPDATE ESS_CARD_APPLY_TB CARD
       SET CARD.AFFIRM_FLAG = DECODE(V_FINISH_FLAG,
                                     1,
                                     DECODE(V_AFFIRM_FLAG,
                                            '1',
                                            '14014308',
                                            '2',
                                            '14014309'),
                                     '14014307')
     WHERE CARD.APPLY_NO = V_APPLY_NO;
     
     -- HMS Nghi thai san
     SELECT CPNY_ID, LEAVE_FROM_TIME, LEAVE_TO_TIME,PERSON_ID,LEAVE_TYPE_CODE, LEAVE_REASON, UPDATED_IP
        INTO V_CPNY_ID, V_LEAVE_FROM_TIME, V_LEAVE_TO_TIME,V_PERSON_ID,V_LEAVE_TYPE_CODE, V_LEAVE_REASON, V_PERSON_IP
        FROM ESS_LEAVE_APPLY_TB
       WHERE APPLY_NO = V_APPLY_NO;
       
       IF V_LEAVE_TYPE_CODE = '27' THEN
      SELECT COUNT(1) INTO V_COUNT FROM HR_SPECIAL_MATTER S WHERE S.PERSON_ID =  V_PERSON_ID AND S.INFOR_DIS_CODE = '14014363';
      IF V_COUNT > 0 THEN 
        UPDATE HR_SPECIAL_MATTER S SET S.START_DATE = V_LEAVE_FROM_TIME,
                                       S.END_DATE = V_LEAVE_TO_TIME,
                                       S.SPECIAL_CONTENT = V_LEAVE_REASON,
                                       S.UPDATED_BY =  V_PERSON_ID,
                                       S.UPDATED_IP = V_PERSON_IP
                WHERE S.PERSON_ID =  V_PERSON_ID AND S.INFOR_DIS_CODE = '14014363';
        ELSE 
          insert into hr_special_matter
          (special_no,
           person_id,
           create_date,
           created_by,
           created_ip,
           START_DATE,
           infor_dis_code,
           END_DATE,
           special_content)
        SELECT hr_special_matter_seq.nextval,
                 ESS.PERSON_ID,
                 SYSDATE,
                 ESS.PERSON_ID,
                 ESS.CREATED_IP,
                 ESS.LEAVE_FROM_TIME,
                 '14014363',
                 ESS.LEAVE_TO_TIME,
                 ESS.LEAVE_REASON
                 FROM ESS_LEAVE_APPLY_TB ESS
       WHERE ESS.APPLY_NO = V_APPLY_NO;
          END IF;
      END IF;
      
  EXCEPTION
    WHEN OTHERS THEN
      v_ret := SQLCODE || '--ERROR: PKG_AFFIRM_EMAIL.PR_AFFIRM_EXECUTE -- ' ||
               SQLERRM;
  END PR_AFFIRM_EXECUTE;

  procedure PR_AFFIRM_CANCEL(V_APPLY_NO   IN VARCHAR2,
                             V_APPLY_TYPE IN VARCHAR2,
                             V_APPLY_FLAG IN VARCHAR2,
                             V_ADMIN_ID   IN VARCHAR2,
                             V_ADMIN_IP   IN VARCHAR2,
                             V_RET        IN OUT VARCHAR2) is
  BEGIN
    V_RET := 'OK';
    --发送邮件
    UPDATE SY_AFFIRM_EMAIL T
       SET T.SEND_FLAG   = 3,
           T.EMAIL_TITLE = '【Approval notice（Cancel）】【CHR】' || T.TITLE,
           T.ACTIVITY    = 1,
           T.AFFIRM_FLAG = 2,
           T.AFFIRM_DATE = DECODE(AFFIRM_TYPE, 3, SYSDATE, AFFIRM_DATE),
           T.UPDATED_BY  = V_ADMIN_ID,
           T.UPDATED_IP  = V_ADMIN_IP
     WHERE T.APPLY_NO = V_APPLY_NO
       AND T.APPLY_TYPE = V_APPLY_TYPE
       AND T.APPLY_FLAG = V_APPLY_FLAG
       AND T.AFFIRM_TYPE = 4;
    --更新当前审批者状态
    UPDATE SY_AFFIRM_EMAIL T
       SET T.ACTIVITY = 3
     WHERE T.APPLY_NO = V_APPLY_NO
       AND T.APPLY_TYPE = V_APPLY_TYPE
       AND T.APPLY_FLAG = V_APPLY_FLAG
       AND T.ACTIVITY = 0;
    --加班
    UPDATE ESS_APPLY_OT OT
       SET OT.AFFIRM_FLAG = '14014310'
     WHERE OT.APPLY_NO = V_APPLY_NO;
    --考勤
    UPDATE ESS_LEAVE_APPLY_TB OT
       SET OT.AFFIRM_FLAG = '14014310'
     WHERE OT.APPLY_NO = V_APPLY_NO;
    --考勤异常
    UPDATE ESS_CARD_APPLY_TB CARD
       SET CARD.AFFIRM_FLAG = '14014310'
     WHERE CARD.APPLY_NO = V_APPLY_NO;
    --更新审批者状态
    UPDATE SY_AFFIRM_EMAIL SY
       SET SY.APPLY_AFFIRM_FLAG = '14014310'
     WHERE SY.APPLY_NO = V_APPLY_NO
       AND SY.APPLY_TYPE = V_APPLY_TYPE
       AND SY.APPLY_FLAG = V_APPLY_FLAG;
    --更新最终结算日
    UPDATE SY_AFFIRM_EMAIL SY
       SET UPDATE_DATE = SYSDATE
     WHERE SY.APPLY_NO = V_APPLY_NO
       AND SY.APPLY_TYPE = V_APPLY_TYPE
       AND SY.APPLY_FLAG = V_APPLY_FLAG;
    --删除考勤申请结果表
    DELETE FROM AR_APPLY_RESULT AR WHERE AR.APPLY_NO = V_APPLY_NO;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE || '--ERROR: PKG_AFFIRM_EMAIL.PR_AFFIRM_CANCEL -- ' ||
               SQLERRM;
  END PR_AFFIRM_CANCEL;

  /************************
  考勤申请确认
  *************************/
  procedure PR_LEAVE_CONFIRM(V_SEQ       IN VARCHAR,
                             V_FLAG      IN VARCHAR,
                             V_HR_COMMENT IN VARCHAR2,
                             V_PERSON_ID IN VARCHAR2,
                             V_ADMIN_IP  IN VARCHAR2,
                             V_RET       IN OUT VARCHAR2) IS
  
    V_LEAVE_FROM_TIME DATE;
    V_LEAVE_TO_TIME   DATE;
    V_CPNY_ID         VARCHAR2(10);
    V_PERSONID        VARCHAR2(10);
    V_TX_USE          VARCHAR2(1000);
    V_LEAVE_TYPE_CODE VARCHAR2(10);
    V_LEAVE_FROM_TIME_STR VARCHAR2(20);
    V_LEAVE_TO_TIME_STR   VARCHAR2(20);
  
    CURSOR CUS_CALENDER(CUR_IN_FROMTIME DATE,
                        CUR_IN_TOTIME   DATE,
                        CUR_CPNY_ID     VARCHAR2) IS
      SELECT TO_CHAR(T.DDATE - 1, 'YYYY/MM/DD') AR_DATE_STR
        FROM AR_CALENDER T
       WHERE T.DDATE BETWEEN CUR_IN_FROMTIME AND CUR_IN_TOTIME + 1
         AND T.CPNY_ID = CUR_CPNY_ID;
  BEGIN
    V_RET := 'OK';
    
    IF V_FLAG = 1 THEN
      DELETE FROM AR_APPLY_RESULT WHERE APPLY_NO = V_SEQ;
      INSERT INTO AR_APPLY_RESULT
        (APPLY_NO,
         PERSON_ID,
         APPLY_TYPE,
         APPLY_DATE,
         FROM_TIME,
         TO_TIME,
         DETAIL_TYPE,
         CREATE_DATE,
         CREATED_BY,
         UPDATE_DATE,
         UPDATED_BY,
         ACTIVITY,
         ORDERNO)
        SELECT APPLY_NO,
               PERSON_ID,
               LEAVE_TYPE_CODE,
               APPLY_TIME,
               LEAVE_FROM_TIME,
               LEAVE_TO_TIME,
               DETAIL_TYPE,
               CREATE_DATE,
               CREATED_BY,
               UPDATE_DATE,
               UPDATED_BY,
               1,
               ORDERNO
          FROM ESS_LEAVE_APPLY_TB
         WHERE APPLY_NO = V_SEQ;
    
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
               TO_CHAR(LEAVE_FROM_TIME, 'YYYY/MM/DD'),
               0,
               SYSDATE,
               TO_CHAR(LEAVE_TO_TIME, 'YYYY/MM/DD'),
               '考勤确认'
          FROM ESS_LEAVE_APPLY_TB EL, HR_EMPLOYEE HR
         WHERE EL.PERSON_ID = HR.PERSON_ID
           AND EL.ACTIVITY = '1'
           AND APPLY_NO = V_SEQ;
           
      --2017/11/1  HTSV项目无关店铺排班表AR_SHOP_SHIFT
      --店铺排班相关操作
      SELECT ESS.LEAVE_FROM_TIME,
             ESS.LEAVE_TO_TIME,
             HR.CPNY_ID,
             HR.PERSON_ID,
             ESS.LEAVE_TYPE_CODE
        INTO V_LEAVE_FROM_TIME, V_LEAVE_TO_TIME, V_CPNY_ID, V_PERSONID,V_LEAVE_TYPE_CODE
        FROM HR_EMPLOYEE HR, ESS_LEAVE_APPLY_TB ESS
       WHERE HR.PERSON_ID = ESS.PERSON_ID
         AND ESS.APPLY_NO = V_SEQ;
      
      
      --循环更新排班表
      /*FOR CALENDER_ROW IN CUS_CALENDER(V_LEAVE_FROM_TIME,
                                       V_LEAVE_TO_TIME,
                                       V_CPNY_ID) LOOP
        IF V_CPNY_ID IN ('HTSV', 'HAE', 'SPC_DL') THEN
          UPDATE AR_SHOP_SHIFT AR
             SET AR.ACTIVITY = 1, AR.UPDATE_DATE = SYSDATE
           WHERE PERSON_ID = V_PERSONID
             AND AR_DATE_STR = CALENDER_ROW.AR_DATE_STR
             AND AR.ACTIVITY = 2;
        ELSE
          UPDATE AR_SHOP_SHIFT_SH AR
             SET AR.ACTIVITY = 1, AR.UPDATE_DATE = SYSDATE
           WHERE PERSON_ID = V_PERSONID
             AND AR_DATE_STR = CALENDER_ROW.AR_DATE_STR
             AND AR.ACTIVITY = 2;
        END IF;
      END LOOP;
    ELSE
      --取消 删除排班数据
      PKG_ESS_LEAVE_EXCEL_IMP.PR_DELETE_SHOP_SHIFT(V_SEQ,V_RET);*/
    END IF;
    IF V_FLAG = 1 AND V_LEAVE_TYPE_CODE = '22'  THEN 
       UPDATE HR_PERSONAL_INFO SET MARITAL_STATUS_CODE = '1710'
        WHERE PERSON_ID = V_PERSONID;
    END IF;
    UPDATE ESS_LEAVE_APPLY_TB
       SET CONFIRM_FLAG = V_FLAG,
           CONFIRM_DATE = SYSDATE,
           HR_COMMENT   = V_HR_COMMENT,
           CONFIRM_BY   = V_PERSON_ID,
           CONFIRM_IP   = V_ADMIN_IP,
           ACTIVITY     = 1
     WHERE APPLY_NO = V_SEQ;
    AR_DETAIL_CHANGESHIFT_PROC(V_CPNY_ID, V_RET);
    
    /*IF V_CPNY_ID IN ('SPC_SH', 'SPC_NJ', 'SPC_HZ') THEN  
    ---------------------后加取消考勤时修改调休 2017.06.14 mxq------------------------------
    V_LEAVE_FROM_TIME_STR := TO_CHAR(V_LEAVE_FROM_TIME,'YYYY/MM/DD');
    V_LEAVE_TO_TIME_STR := TO_CHAR(V_LEAVE_TO_TIME,'YYYY/MM/DD');
    IF V_LEAVE_TYPE_CODE = '14013816' THEN 
            EXECUTE IMMEDIATE 'SELECT NVL(SUM(A.QUANTITY), 0)
                  FROM AR_DETAIL_' || V_CPNY_ID || ' A
                 WHERE A.ITEM_NO IN ( ''141455'')
                 AND (AR_DATE_STR BETWEEN '''||V_LEAVE_FROM_TIME_STR||''' AND '''||V_LEAVE_TO_TIME_STR||''')
                 AND A.PERSON_ID = ''' || V_PERSON_ID || ''''
          INTO V_TX_USE;
    --修改注释掉 2017.06.13 mxq
    
      PR_CLEAN_AR_TX_LGEHN_AFFIRM(TO_CHAR(V_LEAVE_FROM_TIME,'YYYY.MM.DD'),V_PERSONID,V_TX_USE);
    END IF;
    END IF;*/
    -----------------------------------------------------------------------------------------
    
    V_RET := 'OK';
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_RECRUIT_MANAGE.PR_CONFIRM_RECRUIT -- ' ||
               SQLERRM;
      ROLLBACK;
  END;
 /************************
  考勤申请确认
  *************************/
  procedure PR_DELETE_LEAVE_CONFIRM(V_SEQ       IN VARCHAR,
                             V_RET       IN OUT VARCHAR2) IS
  
    V_CPNY_ID         VARCHAR2(10);
    V_LEAVE_FROM_TIME DATE;
    V_LEAVE_TO_TIME   DATE;
    V_PERSON_ID       VARCHAR2(20);
    V_LEAVE_TYPE_CODE  VARCHAR2(20);
    V_TX_USE  VARCHAR2(200);
    V_LEAVE_FROM_TIME_STR VARCHAR2(20);
    V_LEAVE_TO_TIME_STR   VARCHAR2(20);
  BEGIN
    V_RET := 'OK';
  
      DELETE FROM AR_APPLY_RESULT WHERE APPLY_NO = V_SEQ;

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
               TO_CHAR(LEAVE_FROM_TIME, 'YYYY/MM/DD'),
               0,
               SYSDATE,
               TO_CHAR(LEAVE_TO_TIME, 'YYYY/MM/DD'),
               '考勤确认取消'
          FROM ESS_LEAVE_APPLY_TB EL, HR_EMPLOYEE HR
         WHERE EL.PERSON_ID = HR.PERSON_ID
           AND EL.ACTIVITY = '1'
           AND APPLY_NO = V_SEQ;
           
      SELECT CPNY_ID, LEAVE_FROM_TIME, LEAVE_TO_TIME,PERSON_ID,LEAVE_TYPE_CODE
        INTO V_CPNY_ID, V_LEAVE_FROM_TIME, V_LEAVE_TO_TIME,V_PERSON_ID,V_LEAVE_TYPE_CODE
        FROM ESS_LEAVE_APPLY_TB
       WHERE APPLY_NO = V_SEQ;
    /*IF V_CPNY_ID IN ('SPC_SH','SPC_NJ','SPC_HZ') THEN 
    ---------------------后加取消考勤时修改调休 2017.06.14 mxq------------------------------
     V_LEAVE_FROM_TIME_STR := TO_CHAR(V_LEAVE_FROM_TIME,'YYYY/MM/DD');
     V_LEAVE_TO_TIME_STR := TO_CHAR(V_LEAVE_TO_TIME,'YYYY/MM/DD');
     IF V_LEAVE_TYPE_CODE = '14013816' THEN 
            EXECUTE IMMEDIATE 'SELECT NVL(SUM(A.QUANTITY), 0) TX_USE
                  FROM AR_DETAIL_' || V_CPNY_ID || ' A
                 WHERE A.ITEM_NO = ''141455''
                       AND (AR_DATE_STR BETWEEN '''||V_LEAVE_FROM_TIME_STR||''' AND '''||V_LEAVE_TO_TIME_STR||''')
                       AND A.PERSON_ID = ''' || V_PERSON_ID || '''' INTO V_TX_USE;
    --修改注释掉 2017.06.13 mxq
    
      PR_CLEAN_AR_TX_LGEHN_DE_AFFIRM(TO_CHAR(V_LEAVE_FROM_TIME,'YYYY.MM.DD'),V_PERSON_ID,V_TX_USE);
    END IF;
    END IF;
     --------------------------------------------------------------------------------------- */ 
      IF V_CPNY_ID IS NOT NULL THEN 
         AR_DETAIL_CHANGESHIFT_PROC(V_CPNY_ID, V_RET);
      END  IF;
    V_RET := 'OK';
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_RECRUIT_MANAGE.PR_CONFIRM_RECRUIT -- ' ||
               SQLERRM;
      ROLLBACK;
  END;
  
   /************************
  考勤申请确认
  *************************/
  procedure PR_VAC_CONFIRM(V_SEQ       IN VARCHAR,
                             V_FLAG      IN VARCHAR,
                             V_PERSON_ID IN VARCHAR2,
                             V_ADMIN_IP  IN VARCHAR2,
                             V_RET       IN OUT VARCHAR2) IS
  
    V_LEAVE_FROM_TIME DATE;
    V_LEAVE_TO_TIME   DATE;
    V_CPNY_ID         VARCHAR2(10);
    V_PERSONID        VARCHAR2(10);
  
  BEGIN
    V_RET := 'OK';
  
    IF V_FLAG = 1 THEN
      UPDATE AR_VAC_EMP
         SET TOT_VAC_CNT =
             (SELECT TOT_VAC_CNT
                FROM AR_VAC_EMP_APPLY
               WHERE PERSON_ID = V_PERSON_ID
                 AND APPLY_NO = V_SEQ),
             UPDATED_BY = V_PERSON_ID,
             UPDATED_IP = V_ADMIN_IP,
             UPDATE_DATE = SYSDATE,
             IS_LOCKED = 1
       WHERE VACATION_NO = (SELECT VACATION_NO
                              FROM AR_VAC_EMP_APPLY
                             WHERE PERSON_ID = V_PERSON_ID
                               AND APPLY_NO = V_SEQ);
    UPDATE AR_VAC_EMP_APPLY
       SET CONFIRM_FLAG = V_FLAG,
           CONFIRM_DATE = SYSDATE,
           CONFIRM_BY   = V_PERSON_ID,
           CONFIRM_IP   = V_ADMIN_IP,
           ACTIVITY     = 1
     WHERE APPLY_NO = V_SEQ;
    V_RET := 'OK';
  END IF;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_RECRUIT_MANAGE.PR_VAC_CONFIRM -- ' ||
               SQLERRM;
      ROLLBACK;
  END;
  
  /************************
  考勤异常申请确认
  *************************/
  procedure PR_ATTENDANCEEX_CONFIRM(V_SEQ       IN VARCHAR,
                                    V_FLAG      IN VARCHAR,
                                    V_HR_COMMENT IN VARCHAR2,
                                    V_PERSON_ID IN VARCHAR2,
                                    V_ADMIN_IP  IN VARCHAR2,
                                    V_CPNY_ID   IN VARCHAR2,
                                    V_RET       IN OUT VARCHAR2) IS
  BEGIN
    V_RET := 'OK';
  
    IF V_FLAG = 1 THEN
      EXECUTE IMMEDIATE 'INSERT INTO AR_MAC_RECORDS_' || V_CPNY_ID || '
       (RECORD_NO,
         PERSON_ID,
         DOOR_TYPE,
         R_TIME,
         INSERT_BY,
         REMARK,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         ACTIVITY,
         AR_DATE_STR)
         SELECT AR_MAC_RECORDS_APPLY_SEQ.NEXTVAL,
               PERSON_ID,
               ''IN'',
               IN_TIME,
               ''A'',
               APPLY_REASON,
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               1,
               AR_DATE_STR
          FROM ESS_CARD_APPLY_TB
         WHERE APPLY_NO = ''' || V_SEQ || '''
           AND IN_TIME IS NOT NULL ';
      EXECUTE IMMEDIATE 'INSERT INTO AR_MAC_RECORDS_' || V_CPNY_ID || '
        (RECORD_NO,
         PERSON_ID,
         DOOR_TYPE,
         R_TIME,
         INSERT_BY,
         REMARK,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         ACTIVITY,
         AR_DATE_STR)
        SELECT AR_MAC_RECORDS_APPLY_SEQ.NEXTVAL,
               PERSON_ID,
               ''OUT'',
               OUT_TIME,
               ''A'',
               APPLY_REASON,
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               1,
               AR_DATE_STR
          FROM ESS_CARD_APPLY_TB
         WHERE APPLY_NO = ''' || V_SEQ || '''
           AND OUT_TIME IS NOT NULL';
    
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
               AR_DATE_STR,
               0,
               SYSDATE,
               AR_DATE_STR,
               '考勤异常确认'
          FROM ESS_CARD_APPLY_TB EC, HR_EMPLOYEE HR
         WHERE EC.PERSON_ID = HR.PERSON_ID
           AND EC.ACTIVITY = '1'
           AND EC.APPLY_NO = V_SEQ;
    END IF;
  
    UPDATE ESS_CARD_APPLY_TB
       SET CONFIRM_FLAG = V_FLAG,
           CONFIRM_DATE = SYSDATE,
           HR_COMMENT = V_HR_COMMENT,
           CONFIRM_BY   = V_PERSON_ID,
           CONFIRM_IP   = V_ADMIN_IP,
           ACTIVITY     = 1
     WHERE APPLY_NO = V_SEQ;
    AR_DETAIL_CHANGESHIFT_PROC(V_CPNY_ID, V_RET);
    V_RET := 'OK';
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_RECRUIT_MANAGE.PR_CONFIRM_RECRUIT -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  取消考勤异常申请确认
  *************************/
  procedure PR_DELETE_ATTENDANCEEX_CONFIRM(V_SEQ IN VARCHAR,
                                           V_RET IN OUT VARCHAR2) IS
    V_CPNY_ID VARCHAR2(20);
  BEGIN
    V_RET := 'OK';
  
    SELECT HR.CPNY_ID
      into V_CPNY_ID
      FROM ESS_CARD_APPLY_TB EC, HR_EMPLOYEE HR
     WHERE EC.PERSON_ID = HR.PERSON_ID
       AND EC.ACTIVITY = '1'
       AND EC.APPLY_NO = V_SEQ;
  
    EXECUTE IMMEDIATE 'DELETE FROM AR_MAC_RECORDS_' || V_CPNY_ID || '
         WHERE (PERSON_ID,AR_DATE_STR) IN (SELECT PERSON_ID,AR_DATE_STR 
         FROM ESS_CARD_APPLY_TB EC
          WHERE EC.ACTIVITY = ''1''
            AND EC.APPLY_NO = ''' || V_SEQ ||
                      ''') AND INSERT_BY = ''A''';
  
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
             AR_DATE_STR,
             0,
             SYSDATE,
             AR_DATE_STR,
             '考勤异常取消'
        FROM ESS_CARD_APPLY_TB EC, HR_EMPLOYEE HR
       WHERE EC.PERSON_ID = HR.PERSON_ID
         AND EC.ACTIVITY = '1'
         AND EC.APPLY_NO = V_SEQ;
  
    AR_DETAIL_CHANGESHIFT_PROC(V_CPNY_ID, V_RET);
    V_RET := 'OK';
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_RECRUIT_MANAGE.PR_DELETE_ATTENDANCEEX_CONFIRM -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  加班申请确认
  *************************/
  PROCEDURE PR_OT_CONFIRM(V_SEQ       IN VARCHAR,
                          V_FLAG      IN VARCHAR,
                          V_PERSON_ID IN VARCHAR2,
                          V_ADMIN_IP  IN VARCHAR2,
                          V_RET       IN OUT VARCHAR2) IS
    V_CPNY_ID VARCHAR2(10);
    V_DATE VARCHAR2(50);
    V_APPLY_PERSON_ID VARCHAR2(50);
  BEGIN
    V_RET := 'OK';
  
    IF V_FLAG = 1 THEN
      INSERT INTO AR_APPLY_RESULT
        (APPLY_NO,
         PERSON_ID,
         APPLY_TYPE,
         APPLY_DATE,
         FROM_TIME,
         TO_TIME,
         CREATE_DATE,
         CREATED_BY,
         UPDATE_DATE,
         UPDATED_BY,
         ACTIVITY,
         ORDERNO,
         DEDUCT_YN)
        SELECT APPLY_NO,
               PERSON_ID,
               OT_TYPE_CODE,
               APPLY_OT_DATE,
               OT_FROM_TIME,
               OT_TO_TIME,
               --DECODE(OFFSET_YN,'0',OT_TO_TIME,OT_TO_TIME + 1),
               CREATE_DATE,
               CREATED_BY,
               UPDATE_DATE,
               UPDATED_BY,
               1,
               ORDERNO,
               DEDUCT_YN
          FROM ESS_APPLY_OT
         WHERE APPLY_NO = V_SEQ;
    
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
               TO_CHAR(APPLY_OT_DATE, 'YYYY/MM/DD'),
               0,
               SYSDATE,
               TO_CHAR(APPLY_OT_DATE, 'YYYY/MM/DD'),
               '加班确认'
          FROM ESS_APPLY_OT OT, HR_EMPLOYEE HR
         WHERE OT.PERSON_ID = HR.PERSON_ID
           AND OT.ACTIVITY = '1'
           AND OT.APPLY_OT_DATE < SYSDATE+1
           AND APPLY_NO = V_SEQ;
    END IF;
  
    UPDATE ESS_APPLY_OT
       SET CONFIRM_FLAG = V_FLAG,
           CONFIRM_DATE = SYSDATE,
           CONFIRM_BY   = V_PERSON_ID,
           CONFIRM_IP   = V_ADMIN_IP,
           ACTIVITY     = 1
     WHERE APPLY_NO = V_SEQ;
  
    SELECT HR.CPNY_ID,TO_CHAR(APPLY_OT_DATE,'YYYY.MM.DD'),HR.PERSON_ID
      INTO V_CPNY_ID,V_DATE,V_APPLY_PERSON_ID
      FROM HR_EMPLOYEE HR, ESS_APPLY_OT ESS
     WHERE HR.PERSON_ID = ESS.PERSON_ID
       AND ESS.APPLY_NO = V_SEQ;
       
       IF V_CPNY_ID IS NOT NULL THEN 
        AR_DETAIL_CHANGESHIFT_PROC(V_CPNY_ID, V_RET);
        END IF;
        --修改注释掉 2017.06.14 mxq
        /*IF V_CPNY_ID IN ('SPC_SH', 'SPC_NJ', 'SPC_HZ') THEN 
           PR_CLEAN_AR_TX_LGEHN_AFFIRM(V_DATE,V_APPLY_PERSON_ID,0);
        END IF;*/
       
    V_RET := 'OK';
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_RECRUIT_MANAGE.PR_CONFIRM_RECRUIT -- ' ||
               SQLERRM;
      ROLLBACK;
  END;
  
    /************************
  加班申请确认
  *************************/
  PROCEDURE PR_DELETE_OT_CONFIRM(V_SEQ       IN VARCHAR,
                          V_RET       IN OUT VARCHAR2) IS
    V_CPNY_ID VARCHAR2(10);
    V_DATE VARCHAR2(20);
    V_PERSON_ID  VARCHAR2(20);
  BEGIN
    V_RET := 'OK';
          DELETE FROM AR_APPLY_RESULT WHERE APPLY_NO = V_SEQ;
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
               TO_CHAR(APPLY_OT_DATE, 'YYYY/MM/DD'),
               0,
               SYSDATE,
               TO_CHAR(APPLY_OT_DATE, 'YYYY/MM/DD'),
               '加班确认取消'
          FROM ESS_APPLY_OT OT, HR_EMPLOYEE HR
         WHERE OT.PERSON_ID = HR.PERSON_ID
           AND OT.ACTIVITY = '1'
           AND OT.APPLY_OT_DATE < SYSDATE+1
           AND APPLY_NO = V_SEQ;
  
    --明细计算操作
    SELECT MAX(HR.CPNY_ID),TO_CHAR(MAX(APPLY_OT_DATE),'YYYY.MM.DD'),MAX(HR.PERSON_ID)
      INTO V_CPNY_ID,V_DATE,V_PERSON_ID
      FROM HR_EMPLOYEE HR, ESS_APPLY_OT ESS
     WHERE HR.PERSON_ID = ESS.PERSON_ID
       AND ESS.APPLY_NO = V_SEQ;
       
       IF V_CPNY_ID IS NOT NULL THEN
         AR_DETAIL_CHANGESHIFT_PROC(V_CPNY_ID, V_RET);
       END IF;
       
       /*IF V_CPNY_ID IN ('SPC_SH','SPC_NJ','SPC_HZ') THEN 
           PR_CLEAN_AR_TX_LGEHN_AFFIRM(V_DATE,V_PERSON_ID,0);
       END IF;*/
    V_RET := 'OK';
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_RECRUIT_MANAGE.PR_CONFIRM_RECRUIT -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /*********************************
      获取审批人列表
  **********************************/
  FUNCTION GET_AFFIRMOR_LIST(IN_APPLYTYPENO    IN VARCHAR2,
                             IN_PERSONID       IN VARCHAR2,
                             IN_APPLYTYPECODE1 IN VARCHAR2,
                             IN_APPLYLENGTH1   IN VARCHAR2,
                             IN_LANGUAGE   IN VARCHAR2) RETURN VARCHAR2 IS
  
  
    I                NUMBER := 0;
    V_PERSONID_COUNT NUMBER := 0;
    V_AFFIRM_LEVEL   VARCHAR2(10);
    V_LOW_LEVEL      VARCHAR2(10);
    V_HIGH_LEVEL     VARCHAR2(10);
    V_PERSONID_CNT   NUMBER := 0;
  
    V_CPNY_ID               VARCHAR2(20);
    V_POST_FAMILY           VARCHAR2(20);
    V_DUTY_NO               VARCHAR2(20);     --lipeng 2018/01/20
    V_COUNT                 NUMBER := 0;
    V_DEPTNO                VARCHAR2(20);
    V_AFFIRM_OBJECT         VARCHAR2(20);
    V_SQL_OUTSTR2           VARCHAR2(2000);
    V_AFFIRM_OBJECT_SPECIAL VARCHAR2(20);
  
    IN_APPLYTYPECODE VARCHAR2(20);
    IN_APPLYLENGTH   VARCHAR2(20);
  
  BEGIN
    DBMS_OUTPUT.ENABLE(buffer_size => null);
    BEGIN
      SELECT DEPTNO, CPNY_ID, DECODE(POST_FAMILY, '14015813', 'G', 'O'), POSITION_NO
        INTO V_DEPTNO, V_CPNY_ID, V_POST_FAMILY, V_DUTY_NO
        FROM HR_EMPLOYEE
       WHERE PERSON_ID = IN_PERSONID;
    EXCEPTION
      WHEN OTHERS THEN
        V_CPNY_ID := '';
        V_DEPTNO  := '';
    END;
  
    IF IN_APPLYTYPECODE1 IS NULL OR LENGTH(IN_APPLYTYPECODE1) = 0 THEN
      IN_APPLYTYPECODE := IN_APPLYTYPENO;
    ELSE
      IN_APPLYTYPECODE := IN_APPLYTYPECODE1;
    END IF;
  
    IF IN_APPLYLENGTH1 IS NULL OR LENGTH(IN_APPLYLENGTH1) = 0 THEN
      IN_APPLYLENGTH := 1;
    ELSE
      SELECT DECODE(IN_APPLYLENGTH1, 0, 1, IN_APPLYLENGTH1)
        INTO IN_APPLYLENGTH
        FROM DUAL;
    END IF;
  
    SELECT COUNT(1)
      INTO V_COUNT
      FROM ESS_LEAVE_APPLY_PARAM ESS
     WHERE ESS.APPLY_TYPE = IN_APPLYTYPECODE
       AND ESS.CPNY_ID = V_CPNY_ID
       AND ESS.EMP_TYPE = V_POST_FAMILY
       AND ESS.DUTY_NO = V_DUTY_NO
       AND ESS.REFERENCN_FROM_OFFSET < IN_APPLYLENGTH
       AND ESS.REFERENCN_TO_OFFSET >= IN_APPLYLENGTH;
  
    IF V_COUNT = 0 THEN
      
          V_DUTY_NO := 'Q';
          
          SELECT COUNT(1)
          INTO V_COUNT
          FROM ESS_LEAVE_APPLY_PARAM ESS
         WHERE ESS.APPLY_TYPE = IN_APPLYTYPECODE
           AND ESS.CPNY_ID = V_CPNY_ID
           AND ESS.EMP_TYPE = V_POST_FAMILY
           AND ESS.DUTY_NO = V_DUTY_NO
           AND ESS.REFERENCN_FROM_OFFSET < IN_APPLYLENGTH
           AND ESS.REFERENCN_TO_OFFSET >= IN_APPLYLENGTH;
           
      IF V_COUNT = 0 THEN
        
        V_POST_FAMILY := 'Q';
        
      END IF;
    END IF;
  
    SELECT MAX(ESS.AFFIRM_LEVEL), MAX(ESS.HIGH_LEVEL), MAX(ESS.LOW_LEVEL)
      INTO V_AFFIRM_LEVEL, V_HIGH_LEVEL, V_LOW_LEVEL
      FROM ESS_LEAVE_APPLY_PARAM ESS
     WHERE ESS.APPLY_TYPE = IN_APPLYTYPECODE
       AND ESS.CPNY_ID = V_CPNY_ID
       AND ESS.EMP_TYPE = V_POST_FAMILY
       AND ESS.DUTY_NO = V_DUTY_NO
       AND ESS.REFERENCN_FROM_OFFSET < IN_APPLYLENGTH
       AND ESS.REFERENCN_TO_OFFSET >= IN_APPLYLENGTH;
  
    BEGIN
      SELECT COUNT(1)
        INTO V_PERSONID_COUNT
        FROM SY_AFFIRM_RELATION_TB T
       WHERE T.AFFIRM_TYPE_ID = IN_APPLYTYPENO
         AND T.AFFIRM_OBJECT = IN_PERSONID
         AND T.CPNY_ID = V_CPNY_ID
         AND T.ACTIVITY = '1';
      IF (V_PERSONID_COUNT > 0) THEN
        V_AFFIRM_OBJECT := IN_PERSONID;
      ELSE
        V_AFFIRM_OBJECT := V_DEPTNO;
      END IF;
    END;
  
    BEGIN
      --先查找特殊设置表里面的决裁线设置
      SELECT COUNT(1)
        INTO V_PERSONID_CNT
        FROM SY_AFFIRM_RELATION_SPECIAL YT
       WHERE YT.AFFIRM_TYPE_ID = IN_APPLYTYPECODE
         AND YT.AFFIRM_OBJECT = IN_PERSONID
         AND YT.CPNY_ID = V_CPNY_ID
         AND YT.ACTIVITY = '1';
    
      IF (V_PERSONID_CNT > 0) THEN
        V_AFFIRM_OBJECT_SPECIAL := IN_PERSONID;
      elsif V_PERSONID_CNT <= 0 then
        SELECT COUNT(1)
          INTO V_PERSONID_CNT
          FROM SY_AFFIRM_RELATION_SPECIAL YYT
         WHERE YYT.AFFIRM_TYPE_ID = IN_APPLYTYPECODE
           AND YYT.AFFIRM_OBJECT = V_DEPTNO
           AND YYT.CPNY_ID = V_CPNY_ID
           AND YYT.ACTIVITY = '1';
        IF (V_PERSONID_CNT > 0) THEN
          V_AFFIRM_OBJECT_SPECIAL := V_DEPTNO;
        elsif V_PERSONID_CNT <= 0 then
          SELECT COUNT(1)
            INTO V_PERSONID_COUNT
            FROM SY_AFFIRM_RELATION_TB T
           WHERE T.AFFIRM_TYPE_ID = IN_APPLYTYPENO
             AND T.AFFIRM_OBJECT = IN_PERSONID
             AND T.CPNY_ID = V_CPNY_ID
             AND T.ACTIVITY = '1';
          IF (V_PERSONID_COUNT > 0) THEN
            V_AFFIRM_OBJECT := IN_PERSONID;
          ELSE
            V_AFFIRM_OBJECT := V_DEPTNO;
          END IF;
        end if;
      end if;
    END;
  
    BEGIN
    
      IF (V_AFFIRM_OBJECT_SPECIAL IS NOT NULL AND
         LENGTH(V_AFFIRM_OBJECT_SPECIAL) > 0) THEN
        V_SQL_OUTSTR2 := ' SELECT EMPID, LOCAL_NAME, POSITION_NO,get_dept_name(DEPTNO,''' ||
                         IN_LANGUAGE ||
                         ''') DEPTNAME,
                         get_global_name(POSITION_NO,''' ||
                         IN_LANGUAGE ||
                         ''') POSITION_NAME, AFFIRMOR_ID, ROWNUM AS AFFIRM_LEVEL' ||
                         ' FROM (SELECT * FROM (SELECT TEMP.*,' ||
                         ' ROW_NUMBER() OVER(PARTITION BY AFFIRMOR_ID ORDER BY AFFIRM_LEVEL DESC) CN' ||
                         ' FROM ( SELECT * FROM (SELECT HR.EMPID, HR.LOCAL_NAME, HR.POSITION_NO, HR.DEPTNO, HR.POST_GRADE_NO,TB.AFFIRMOR_ID, TB.AFFIRM_LEVEL' ||
                         ' FROM SY_AFFIRM_RELATION_SPECIAL TB, HR_EMPLOYEE HR' ||
                         ' WHERE TB.AFFIRMOR_ID = HR.PERSON_ID' ||
                         ' AND TB.AFFIRM_TYPE_ID = ''' || IN_APPLYTYPECODE || '''' ||
                         ' AND TB.AFFIRM_OBJECT = ''' ||
                         V_AFFIRM_OBJECT_SPECIAL || '''' ||
                         ' AND TB.CPNY_ID = ''' || V_CPNY_ID || '''' ||
                         ' AND TB.ACTIVITY = ''1''';
        V_SQL_OUTSTR2 := V_SQL_OUTSTR2 ||
                         ' AND (HR.DATE_LEFT > SYSDATE OR HR.DATE_LEFT IS NULL) ORDER BY AFFIRM_LEVEL)) TEMP)' ||
                         ' WHERE CN = 1 ORDER BY AFFIRM_LEVEL)';
      
      ELSE
        V_SQL_OUTSTR2 := ' SELECT EMPID, LOCAL_NAME, POSITION_NO, 
                         GET_GLOBAL_NAME(POSITION_NO, ''' ||
                         IN_LANGUAGE ||
                         ''') POSITION_NAME,   
                         get_dept_name(DEPTNO,''' ||
                         IN_LANGUAGE ||
                         ''') DEPTNAME,
                       get_global_name(POST_GRADE_NO,''' ||
                         IN_LANGUAGE ||
                         ''') POSTIONNAME, AFFIRMOR_ID, ROWNUM AS AFFIRM_LEVEL' ||
                         ' FROM (SELECT * FROM (SELECT TEMP.*,' ||
                         ' ROW_NUMBER() OVER(PARTITION BY AFFIRMOR_ID ORDER BY AFFIRM_LEVEL DESC) CN' ||
                         ' FROM ( SELECT * FROM (SELECT HR.EMPID, HR.LOCAL_NAME, HR.POSITION_NO, HR.DEPTNO, HR.POST_GRADE_NO,T.AFFIRMOR_ID, T.AFFIRM_LEVEL' ||
                         ' FROM SY_AFFIRM_RELATION_TB T, HR_EMPLOYEE HR' ||
                         ' WHERE T.AFFIRMOR_ID = HR.PERSON_ID' ||
                         ' AND T.AFFIRMOR_ID <> ''' || IN_PERSONID || '''' ||
                         ' AND T.AFFIRM_TYPE_ID = ''' || IN_APPLYTYPENO || '''' ||
                         ' AND T.AFFIRM_OBJECT = ''' || V_AFFIRM_OBJECT || '''' ||
                         ' AND T.CPNY_ID = ''' || V_CPNY_ID || '''';
      
        V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' AND T.ACTIVITY = ''1''';
      
        IF V_LOW_LEVEL IS NOT NULL AND V_HIGH_LEVEL IS NOT NULL THEN
          V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' AND EXISTS ( ' ||
                           ' SELECT 1 FROM SY_AFFIRM_LEVEL_SETUP A WHERE A.DUTY = HR.POSITION_NO AND A.CPNY_ID = HR.CPNY_ID ' ||
                           ' AND A.AFFIRM_LEVEL >= ' || V_LOW_LEVEL ||
                           ' AND A.AFFIRM_LEVEL <= ' || V_HIGH_LEVEL || ')';
        END IF;
      
        V_SQL_OUTSTR2 := V_SQL_OUTSTR2 ||
                         ' AND (HR.DATE_LEFT > SYSDATE OR HR.DATE_LEFT IS NULL) ORDER BY AFFIRM_LEVEL)';
        IF V_AFFIRM_LEVEL IS NOT NULL THEN
          V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' WHERE ROWNUM <= ''' ||
                           V_AFFIRM_LEVEL || '''';
        END IF;
      
        V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' ) TEMP)' ||
                         ' WHERE CN = 1 ORDER BY AFFIRM_LEVEL)';
      
      END IF;
    
      DBMS_OUTPUT.PUT_LINE('===========');
      I := 0;
      WHILE I * 150 <= LENGTH(V_SQL_OUTSTR2) LOOP
        DBMS_OUTPUT.PUT_LINE(SUBSTR(V_SQL_OUTSTR2, I * 150 + 1, 150));
        I := I + 1;
      END LOOP;
      DBMS_OUTPUT.PUT_LINE('===========');
    END;
  
    RETURN V_SQL_OUTSTR2;
  END;

  /*********************************
      获取审批人列表
  **********************************/
  FUNCTION GET_AFFIRMOR_LIST_NEW(IN_APPLYTYPENO    IN VARCHAR2,
                                 IN_PERSONID       IN VARCHAR2,
                                 IN_APPLYTYPECODE1 IN VARCHAR2,
                                 IN_APPLYLENGTH1   IN VARCHAR2)
    RETURN VARCHAR2 IS
  
    I                NUMBER := 0;
    V_PERSONID_COUNT NUMBER := 0;
    V_AFFIRM_LEVEL   VARCHAR2(10);
    V_LOW_LEVEL      VARCHAR2(10);
    V_HIGH_LEVEL     VARCHAR2(10);
    V_LANGAGE        VARCHAR2(10) := 'zh';
    V_PERSONID_CNT   NUMBER := 0;
  
    V_CPNY_ID               VARCHAR2(20);
    V_POST_FAMILY           VARCHAR2(20);
    V_COUNT                 NUMBER := 0;
    V_DEPTNO                VARCHAR2(20);
    V_AFFIRM_OBJECT         VARCHAR2(20);
    V_SQL_OUTSTR2           VARCHAR2(2000);
    V_AFFIRM_OBJECT_SPECIAL VARCHAR2(20);
  
    IN_APPLYTYPECODE VARCHAR2(20);
    IN_APPLYLENGTH   VARCHAR2(20);
  
  BEGIN
    DBMS_OUTPUT.ENABLE(buffer_size => null);
    BEGIN
      SELECT DEPTNO, CPNY_ID, DECODE(POST_FAMILY, '14015813', 'G', 'O')
        INTO V_DEPTNO, V_CPNY_ID, V_POST_FAMILY
        FROM HR_EMPLOYEE
       WHERE PERSON_ID = IN_PERSONID;
    EXCEPTION
      WHEN OTHERS THEN
        V_CPNY_ID := '';
        V_DEPTNO  := '';
    END;
  
    IF IN_APPLYTYPECODE1 IS NULL OR LENGTH(IN_APPLYTYPECODE1) = 0 THEN
      IN_APPLYTYPECODE := IN_APPLYTYPENO;
    ELSE
      IN_APPLYTYPECODE := IN_APPLYTYPECODE1;
    END IF;
  
    IF IN_APPLYLENGTH1 IS NULL OR LENGTH(IN_APPLYLENGTH1) = 0 THEN
      IN_APPLYLENGTH := 1;
    ELSE
      SELECT DECODE(IN_APPLYLENGTH1, 0, 1, IN_APPLYLENGTH1)
        INTO IN_APPLYLENGTH
        FROM DUAL;
    END IF;
  
    SELECT COUNT(1)
      INTO V_COUNT
      FROM ESS_LEAVE_APPLY_PARAM ESS
     WHERE ESS.APPLY_TYPE = IN_APPLYTYPECODE
       AND ESS.CPNY_ID = V_CPNY_ID
       AND ESS.EMP_TYPE = V_POST_FAMILY
       AND ESS.REFERENCN_FROM_OFFSET < IN_APPLYLENGTH
       AND ESS.REFERENCN_TO_OFFSET >= IN_APPLYLENGTH;
  
    IF V_COUNT = 0 THEN
      V_POST_FAMILY := 'Q';
    END IF;
  
    SELECT MAX(ESS.AFFIRM_LEVEL), MAX(ESS.HIGH_LEVEL), MAX(ESS.LOW_LEVEL)
      INTO V_AFFIRM_LEVEL, V_HIGH_LEVEL, V_LOW_LEVEL
      FROM ESS_LEAVE_APPLY_PARAM ESS
     WHERE ESS.APPLY_TYPE = IN_APPLYTYPECODE
       AND ESS.CPNY_ID = V_CPNY_ID
       AND ESS.EMP_TYPE = V_POST_FAMILY
       AND ESS.REFERENCN_FROM_OFFSET < IN_APPLYLENGTH
       AND ESS.REFERENCN_TO_OFFSET >= IN_APPLYLENGTH;
  
    BEGIN
      SELECT COUNT(1)
        INTO V_PERSONID_COUNT
        FROM SY_AFFIRM_RELATION_TB T
       WHERE T.AFFIRM_TYPE_ID = IN_APPLYTYPENO
         AND T.AFFIRM_OBJECT = IN_PERSONID
         AND T.CPNY_ID = V_CPNY_ID
         AND T.ACTIVITY = '1';
      IF (V_PERSONID_COUNT > 0) THEN
        V_AFFIRM_OBJECT := IN_PERSONID;
      ELSE
        V_AFFIRM_OBJECT := V_DEPTNO;
      END IF;
    END;
  
    BEGIN
      --先查找特殊设置表里面的决裁线设置
      SELECT COUNT(1)
        INTO V_PERSONID_CNT
        FROM SY_AFFIRM_RELATION_SPECIAL YT
       WHERE YT.AFFIRM_TYPE_ID = IN_APPLYTYPECODE
         AND YT.AFFIRM_OBJECT = IN_PERSONID
         AND YT.CPNY_ID = V_CPNY_ID
         AND YT.ACTIVITY = '1';
    
      IF (V_PERSONID_CNT > 0) THEN
        V_AFFIRM_OBJECT_SPECIAL := IN_PERSONID;
      elsif V_PERSONID_CNT <= 0 then
        SELECT COUNT(1)
          INTO V_PERSONID_CNT
          FROM SY_AFFIRM_RELATION_SPECIAL YYT
         WHERE YYT.AFFIRM_TYPE_ID = IN_APPLYTYPECODE
           AND YYT.AFFIRM_OBJECT = V_DEPTNO
           AND YYT.CPNY_ID = V_CPNY_ID
           AND YYT.ACTIVITY = '1';
        IF (V_PERSONID_CNT > 0) THEN
          V_AFFIRM_OBJECT_SPECIAL := V_DEPTNO;
        elsif V_PERSONID_CNT <= 0 then
          SELECT COUNT(1)
            INTO V_PERSONID_COUNT
            FROM SY_AFFIRM_RELATION_TB T
           WHERE T.AFFIRM_TYPE_ID = IN_APPLYTYPENO
             AND T.AFFIRM_OBJECT = IN_PERSONID
             AND T.CPNY_ID = V_CPNY_ID
             AND T.ACTIVITY = '1';
          IF (V_PERSONID_COUNT > 0) THEN
            V_AFFIRM_OBJECT := IN_PERSONID;
          ELSE
            V_AFFIRM_OBJECT := V_DEPTNO;
          END IF;
        end if;
      end if;
    END;
  
    BEGIN
    
      IF (V_AFFIRM_OBJECT_SPECIAL IS NOT NULL AND
         LENGTH(V_AFFIRM_OBJECT_SPECIAL) > 0) THEN
        V_SQL_OUTSTR2 := ' SELECT EMPID, LOCAL_NAME, POSITION_NO,get_dept_name(DEPTNO,''' ||
                         V_LANGAGE ||
                         ''') DEPTNAME,
                         get_global_name(POST_GRADE_NO,''' ||
                         V_LANGAGE ||
                         ''') POSTIONNAME, AFFIRMOR_ID, ROWNUM AS AFFIRM_LEVEL' ||
                         ' FROM (SELECT * FROM (SELECT TEMP.*,' ||
                         ' ROW_NUMBER() OVER(PARTITION BY AFFIRMOR_ID ORDER BY AFFIRM_LEVEL DESC) CN' ||
                         ' FROM ( SELECT * FROM (SELECT HR.EMPID, HR.LOCAL_NAME, HR.POSITION_NO, HR.DEPTNO, HR.POST_GRADE_NO,TB.AFFIRMOR_ID, TB.AFFIRM_LEVEL' ||
                         ' FROM SY_AFFIRM_RELATION_SPECIAL TB, HR_EMPLOYEE HR' ||
                         ' WHERE TB.AFFIRMOR_ID = HR.PERSON_ID' ||
                         ' AND TB.AFFIRM_TYPE_ID = ''' || IN_APPLYTYPECODE || '''' ||
                         ' AND TB.AFFIRM_OBJECT = ''' ||
                         V_AFFIRM_OBJECT_SPECIAL || '''' ||
                         ' AND TB.CPNY_ID = ''' || V_CPNY_ID || '''' ||
                         ' AND TB.ACTIVITY = ''1''';
        V_SQL_OUTSTR2 := V_SQL_OUTSTR2 ||
                         ' AND (HR.DATE_LEFT > SYSDATE OR HR.DATE_LEFT IS NULL) ORDER BY AFFIRM_LEVEL)) TEMP)' ||
                         ' WHERE CN = 1 ORDER BY AFFIRM_LEVEL)';
      
      ELSE
        V_SQL_OUTSTR2 := ' SELECT EMPID, LOCAL_NAME, POSITION_NO, 
                         GET_GLOBAL_NAME(POSITION_NO, ''' ||
                         V_LANGAGE ||
                         ''') POSITION_NAME,   
                         get_dept_name(DEPTNO,''' ||
                         V_LANGAGE ||
                         ''') DEPTNAME,
                       get_global_name(POST_GRADE_NO,''' ||
                         V_LANGAGE ||
                         ''') POSTIONNAME, AFFIRMOR_ID, ROWNUM AS AFFIRM_LEVEL' ||
                         ' FROM (SELECT * FROM (SELECT TEMP.*,' ||
                         ' ROW_NUMBER() OVER(PARTITION BY AFFIRMOR_ID ORDER BY AFFIRM_LEVEL DESC) CN' ||
                         ' FROM ( SELECT * FROM (SELECT HR.EMPID, HR.LOCAL_NAME, HR.POSITION_NO, HR.DEPTNO, HR.POST_GRADE_NO,T.AFFIRMOR_ID, T.AFFIRM_LEVEL' ||
                         ' FROM SY_AFFIRM_RELATION_TB T, HR_EMPLOYEE HR' ||
                         ' WHERE T.AFFIRMOR_ID = HR.PERSON_ID' ||
                         ' AND T.AFFIRMOR_ID <> ''' || IN_PERSONID || '''' ||
                         ' AND T.AFFIRM_TYPE_ID = ''' || IN_APPLYTYPENO || '''' ||
                         ' AND T.AFFIRM_OBJECT = ''' || V_AFFIRM_OBJECT || '''' ||
                         ' AND T.CPNY_ID = ''' || V_CPNY_ID || '''';
      
        V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' AND T.ACTIVITY = ''1''';
      
        IF V_LOW_LEVEL IS NOT NULL AND V_HIGH_LEVEL IS NOT NULL THEN
          V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' AND EXISTS ( ' ||
                           ' SELECT 1 FROM SY_AFFIRM_LEVEL_SETUP A WHERE A.DUTY = HR.POSITION_NO AND A.CPNY_ID = HR.CPNY_ID ' ||
                           ' AND A.AFFIRM_LEVEL >= ' || V_LOW_LEVEL ||
                           ' AND A.AFFIRM_LEVEL <= ' || V_HIGH_LEVEL || ')';
        END IF;
      
        V_SQL_OUTSTR2 := V_SQL_OUTSTR2 ||
                         ' AND (HR.DATE_LEFT > SYSDATE OR HR.DATE_LEFT IS NULL) ORDER BY AFFIRM_LEVEL)';
        IF V_AFFIRM_LEVEL IS NOT NULL THEN
          V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' WHERE ROWNUM <= ''' ||
                           V_AFFIRM_LEVEL || '''';
        END IF;
      
        V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' ) TEMP)' ||
                         ' WHERE CN = 1 ORDER BY AFFIRM_LEVEL)';
      
      END IF;
    
      DBMS_OUTPUT.PUT_LINE('===========');
      I := 0;
      WHILE I * 150 <= LENGTH(V_SQL_OUTSTR2) LOOP
        DBMS_OUTPUT.PUT_LINE(SUBSTR(V_SQL_OUTSTR2, I * 150 + 1, 150));
        I := I + 1;
      END LOOP;
      DBMS_OUTPUT.PUT_LINE('===========');
    END;
  
    RETURN V_SQL_OUTSTR2;
  END;
  
   --Cải tiến GET_AFFIRMOR_LIST
  FUNCTION GET_AFFIRMOR_LIST_IMPROVE(
    IN_APPLYTYPENO    IN VARCHAR2,
    IN_PERSONID       IN VARCHAR2,
    IN_APPLYTYPECODE1 IN VARCHAR2,
    IN_APPLYLENGTH1   IN VARCHAR2,
    IN_LANGUAGE       IN VARCHAR2
) RETURN SYS_REFCURSOR IS 
  
    V_RESULT         SYS_REFCURSOR; -- Thêm biến con trỏ để chứa kết quả
    I                NUMBER := 0;
    V_PERSONID_COUNT NUMBER := 0;
    V_AFFIRM_LEVEL   VARCHAR2(10);
    V_LOW_LEVEL      VARCHAR2(10);
    V_HIGH_LEVEL     VARCHAR2(10);
    V_PERSONID_CNT   NUMBER := 0;
  
    V_CPNY_ID               VARCHAR2(20);
    V_POST_FAMILY           VARCHAR2(20);
    V_DUTY_NO               VARCHAR2(20);      --lipeng 2018/01/20
    V_COUNT                 NUMBER := 0;
    V_DEPTNO                VARCHAR2(20);
    V_AFFIRM_OBJECT         VARCHAR2(20);
    V_SQL_OUTSTR2           VARCHAR2(4000);    -- Tăng kích thước chuỗi để an toàn
    V_AFFIRM_OBJECT_SPECIAL VARCHAR2(20);
  
    IN_APPLYTYPECODE VARCHAR2(20);
    IN_APPLYLENGTH   VARCHAR2(20);
  
BEGIN
    BEGIN
      SELECT DEPTNO, CPNY_ID, DECODE(POST_FAMILY, '14015813', 'G', 'O'), POSITION_NO
        INTO V_DEPTNO, V_CPNY_ID, V_POST_FAMILY, V_DUTY_NO
        FROM HR_EMPLOYEE
       WHERE PERSON_ID = IN_PERSONID;
    EXCEPTION
      WHEN OTHERS THEN
        V_CPNY_ID := '';
        V_DEPTNO  := '';
    END;
  
    IF IN_APPLYTYPECODE1 IS NULL OR LENGTH(IN_APPLYTYPECODE1) = 0 THEN
      IN_APPLYTYPECODE := IN_APPLYTYPENO;
    ELSE
      IN_APPLYTYPECODE := IN_APPLYTYPECODE1;
    END IF;
  
    IF IN_APPLYLENGTH1 IS NULL OR LENGTH(IN_APPLYLENGTH1) = 0 THEN
      IN_APPLYLENGTH := 1;
    ELSE
      SELECT DECODE(IN_APPLYLENGTH1, 0, 1, IN_APPLYLENGTH1)
        INTO IN_APPLYLENGTH
        FROM DUAL;
    END IF;
  
    SELECT COUNT(1)
      INTO V_COUNT
      FROM ESS_LEAVE_APPLY_PARAM ESS
     WHERE ESS.APPLY_TYPE = IN_APPLYTYPECODE
       AND ESS.CPNY_ID = V_CPNY_ID
       AND ESS.EMP_TYPE = V_POST_FAMILY
       AND ESS.DUTY_NO = V_DUTY_NO
       AND ESS.REFERENCN_FROM_OFFSET < IN_APPLYLENGTH
       AND ESS.REFERENCN_TO_OFFSET >= IN_APPLYLENGTH;
  
    IF V_COUNT = 0 THEN
          V_DUTY_NO := 'Q';
          SELECT COUNT(1)
          INTO V_COUNT
          FROM ESS_LEAVE_APPLY_PARAM ESS
         WHERE ESS.APPLY_TYPE = IN_APPLYTYPECODE
           AND ESS.CPNY_ID = V_CPNY_ID
           AND ESS.EMP_TYPE = V_POST_FAMILY
           AND ESS.DUTY_NO = V_DUTY_NO
           AND ESS.REFERENCN_FROM_OFFSET < IN_APPLYLENGTH
           AND ESS.REFERENCN_TO_OFFSET >= IN_APPLYLENGTH;
           
      IF V_COUNT = 0 THEN
        V_POST_FAMILY := 'Q';
      END IF;
    END IF;
  
    SELECT MAX(ESS.AFFIRM_LEVEL), MAX(ESS.HIGH_LEVEL), MAX(ESS.LOW_LEVEL)
      INTO V_AFFIRM_LEVEL, V_HIGH_LEVEL, V_LOW_LEVEL
      FROM ESS_LEAVE_APPLY_PARAM ESS
     WHERE ESS.APPLY_TYPE = IN_APPLYTYPECODE
       AND ESS.CPNY_ID = V_CPNY_ID
       AND ESS.EMP_TYPE = V_POST_FAMILY
       AND ESS.DUTY_NO = V_DUTY_NO
       AND ESS.REFERENCN_FROM_OFFSET < IN_APPLYLENGTH
       AND ESS.REFERENCN_TO_OFFSET >= IN_APPLYLENGTH;
  
    BEGIN
      SELECT COUNT(1)
        INTO V_PERSONID_COUNT
        FROM SY_AFFIRM_RELATION_TB T
       WHERE T.AFFIRM_TYPE_ID = IN_APPLYTYPENO
         AND T.AFFIRM_OBJECT = IN_PERSONID
         AND T.CPNY_ID = V_CPNY_ID
         AND T.ACTIVITY = '1';
         
      IF (V_PERSONID_COUNT > 0) THEN
        V_AFFIRM_OBJECT := IN_PERSONID;
      ELSE
        V_AFFIRM_OBJECT := V_DEPTNO;
      END IF;
    END;
  
    BEGIN
      -- Tìm kiếm trong bảng thiết lập đặc biệt (Special setup)
      SELECT COUNT(1)
        INTO V_PERSONID_CNT
        FROM SY_AFFIRM_RELATION_SPECIAL YT
       WHERE YT.AFFIRM_TYPE_ID = IN_APPLYTYPECODE
         AND YT.AFFIRM_OBJECT = IN_PERSONID
         AND YT.CPNY_ID = V_CPNY_ID
         AND YT.ACTIVITY = '1';
  
      IF (V_PERSONID_CNT > 0) THEN
        V_AFFIRM_OBJECT_SPECIAL := IN_PERSONID;
      ELSIF V_PERSONID_CNT <= 0 THEN
        SELECT COUNT(1)
          INTO V_PERSONID_CNT
          FROM SY_AFFIRM_RELATION_SPECIAL YYT
         WHERE YYT.AFFIRM_TYPE_ID = IN_APPLYTYPECODE
           AND YYT.AFFIRM_OBJECT = V_DEPTNO
           AND YYT.CPNY_ID = V_CPNY_ID
           AND YYT.ACTIVITY = '1';
           
        IF (V_PERSONID_CNT > 0) THEN
          V_AFFIRM_OBJECT_SPECIAL := V_DEPTNO;
        ELSIF V_PERSONID_CNT <= 0 THEN
          SELECT COUNT(1)
            INTO V_PERSONID_COUNT
            FROM SY_AFFIRM_RELATION_TB T
           WHERE T.AFFIRM_TYPE_ID = IN_APPLYTYPENO
             AND T.AFFIRM_OBJECT = IN_PERSONID
             AND T.CPNY_ID = V_CPNY_ID
             AND T.ACTIVITY = '1';
             
          IF (V_PERSONID_COUNT > 0) THEN
            V_AFFIRM_OBJECT := IN_PERSONID;
          ELSE
            V_AFFIRM_OBJECT := V_DEPTNO;
          END IF;
        END IF;
      END IF;
    END;
  
    BEGIN
      IF (V_AFFIRM_OBJECT_SPECIAL IS NOT NULL AND LENGTH(V_AFFIRM_OBJECT_SPECIAL) > 0) THEN
        V_SQL_OUTSTR2 := ' SELECT EMPID, LOCAL_NAME, POSITION_NO,get_dept_name(DEPTNO,''' || IN_LANGUAGE || ''') DEPT_NAME, ' ||
                         ' get_global_name(POSITION_NO,''' || IN_LANGUAGE || ''') POSITION_NAME, AFFIRMOR_ID, ROWNUM AS AFFIRM_LEVEL' ||
                         ' FROM (SELECT * FROM (SELECT TEMP.*,' ||
                         ' ROW_NUMBER() OVER(PARTITION BY AFFIRMOR_ID ORDER BY AFFIRM_LEVEL DESC) CN' ||
                         ' FROM ( SELECT * FROM (SELECT HR.EMPID, HR.LOCAL_NAME, HR.POSITION_NO, HR.DEPTNO, HR.POST_GRADE_NO,TB.AFFIRMOR_ID, TB.AFFIRM_LEVEL' ||
                         ' FROM SY_AFFIRM_RELATION_SPECIAL TB, HR_EMPLOYEE HR' ||
                         ' WHERE TB.AFFIRMOR_ID = HR.PERSON_ID' ||
                         ' AND TB.AFFIRM_TYPE_ID = ''' || IN_APPLYTYPECODE || '''' ||
                         ' AND TB.AFFIRM_OBJECT = ''' || V_AFFIRM_OBJECT_SPECIAL || '''' ||
                         ' AND TB.CPNY_ID = ''' || V_CPNY_ID || '''' ||
                         ' AND TB.ACTIVITY = ''1''';
                         
        V_SQL_OUTSTR2 := V_SQL_OUTSTR2 ||
                         ' AND (HR.DATE_LEFT > SYSDATE OR HR.DATE_LEFT IS NULL) ORDER BY AFFIRM_LEVEL)) TEMP)' ||
                         ' WHERE CN = 1 ORDER BY AFFIRM_LEVEL)';
  
      ELSE
        V_SQL_OUTSTR2 := ' SELECT EMPID, LOCAL_NAME, POSITION_NO, ' ||
                         ' GET_GLOBAL_NAME(POSITION_NO, ''' || IN_LANGUAGE || ''') POSITION_NAME, ' ||
                         ' get_dept_name(DEPTNO,''' || IN_LANGUAGE || ''') DEPT_NAME, ' ||
                         ' get_global_name(POST_GRADE_NO,''' || IN_LANGUAGE || ''') POSTIONNAME, AFFIRMOR_ID, ROWNUM AS AFFIRM_LEVEL' ||
                         ' FROM (SELECT * FROM (SELECT TEMP.*,' ||
                         ' ROW_NUMBER() OVER(PARTITION BY AFFIRMOR_ID ORDER BY AFFIRM_LEVEL DESC) CN' ||
                         ' FROM ( SELECT * FROM (SELECT HR.EMPID, HR.LOCAL_NAME, HR.POSITION_NO, HR.DEPTNO, HR.POST_GRADE_NO,T.AFFIRMOR_ID, T.AFFIRM_LEVEL' ||
                         ' FROM SY_AFFIRM_RELATION_TB T, HR_EMPLOYEE HR' ||
                         ' WHERE T.AFFIRMOR_ID = HR.PERSON_ID' ||
                         ' AND T.AFFIRMOR_ID <> ''' || IN_PERSONID || '''' ||
                         ' AND T.AFFIRM_TYPE_ID = ''' || IN_APPLYTYPENO || '''' ||
                         ' AND T.AFFIRM_OBJECT = ''' || V_AFFIRM_OBJECT || '''' ||
                         ' AND T.CPNY_ID = ''' || V_CPNY_ID || '''';
  
        V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' AND T.ACTIVITY = ''1''';
  
        IF V_LOW_LEVEL IS NOT NULL AND V_HIGH_LEVEL IS NOT NULL THEN
          V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' AND EXISTS ( ' ||
                           ' SELECT 1 FROM SY_AFFIRM_LEVEL_SETUP A WHERE A.DUTY = HR.POSITION_NO AND A.CPNY_ID = HR.CPNY_ID ' ||
                           ' AND A.AFFIRM_LEVEL >= ' || V_LOW_LEVEL ||
                           ' AND A.AFFIRM_LEVEL <= ' || V_HIGH_LEVEL || ')';
        END IF;
  
        V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' AND (HR.DATE_LEFT > SYSDATE OR HR.DATE_LEFT IS NULL) ORDER BY AFFIRM_LEVEL)';
        
        IF V_AFFIRM_LEVEL IS NOT NULL THEN
          V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' WHERE ROWNUM <= ''' || V_AFFIRM_LEVEL || '''';
        END IF;
  
        V_SQL_OUTSTR2 := V_SQL_OUTSTR2 || ' ) TEMP)' || ' WHERE CN = 1 ORDER BY AFFIRM_LEVEL)';
  
      END IF;
      
    END;
   DBMS_OUTPUT.PUT_LINE(V_SQL_OUTSTR2 );
    -- Thực thi câu SQL động và trả về dữ liệu qua con trỏ
    OPEN V_RESULT FOR V_SQL_OUTSTR2;
    RETURN V_RESULT;

END;
 ---调休清算，审批通过后执行  2017.06.14 MXQ
procedure PR_CLEAN_AR_TX_LGEHN_AFFIRM  (IN_DATE_STR  VARCHAR2,
                                        IN_PERSON_ID VARCHAR2,
                                        IN_TX_USE    VARCHAR2) IS
     VAR_DATE        DATE := TO_DATE(IN_DATE_STR,'YYYY.MM.DD'); 

BEGIN      
       IF TO_CHAR(VAR_DATE,'YYYYMM')  <> TO_CHAR(sysdate,'YYYYMM')  THEN
        --更新本月总数剩余数
           UPDATE AR_TX_EMP TX
             SET TX.TOTAL_TX = pkg_ar_tx.AR_GET_TX_TOTAL(GET_AR_MONTH_HR(VAR_DATE,TX.CPNY_ID), 
                                               TX.CPNY_ID,
                                               TX.PERSON_ID),
                 TX.LEAVE_TX   = pkg_ar_tx.AR_GET_TX_TOTAL(GET_AR_MONTH_HR(VAR_DATE,TX.CPNY_ID), 
                                             TX.CPNY_ID,
                                             TX.PERSON_ID),
                 TX.UPDATE_DATE = SYSDATE
           WHERE TX.AR_MONTH = GET_AR_MONTH_HR(VAR_DATE, TX.CPNY_ID)
             AND TX.CPNY_ID IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ') 
             AND PERSON_ID = IN_PERSON_ID;
             
               --更新过期的调休月的剩余及清算
          MERGE INTO AR_TX_EMP T1
          USING (SELECT PERSON_ID, IN_TX_USE TIAOXIU_HOURS, CPNY_ID, EMPID
                   FROM HR_EMPLOYEE AR
                  WHERE IN_TX_USE  > 0  AND PERSON_ID = IN_PERSON_ID) T2
          ON (T1.PERSON_ID = T2.PERSON_ID AND T1.AR_MONTH = TO_CHAR(ADD_MONTHS(VAR_DATE, -2), 'YYYYMM'))
          WHEN MATCHED THEN  
            UPDATE
               SET  T1.USE_TX   = T1.USE_TX + T2.TIAOXIU_HOURS,  
                    T1.LEAVE_TX = T1.LEAVE_TX - T2.TIAOXIU_HOURS,
                    T1.UPDATE_DATE = SYSDATE
          WHEN NOT MATCHED THEN
            INSERT
              (SEQ,
               CPNY_ID,
               EMPID,
               PERSON_ID,
               AR_MONTH,
               TOTAL_TX,
               USE_TX,
               LEAVE_TX)
            VALUES
              (AR_EMP_TX_SEQ.NEXTVAL,
               T2.CPNY_ID,
               T2.EMPID,
               T2.PERSON_ID,
               TO_CHAR(ADD_MONTHS(VAR_DATE, -2), 'YYYYMM'),
               0,
               T2.TIAOXIU_HOURS,
               0 - T2.TIAOXIU_HOURS);
           --更新负数到下个月已使用
          MERGE INTO AR_TX_EMP T1
          USING (SELECT AR.LEAVE_TX, AR.PERSON_ID, AR.EMPID, AR.CPNY_ID
                   FROM AR_TX_EMP AR
                  WHERE AR.AR_MONTH =
                        TO_CHAR(ADD_MONTHS(VAR_DATE, -2),
                                'YYYYMM')
                    AND CPNY_ID IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID
                    AND AR.LEAVE_TX < 0) T2
          ON (T1.PERSON_ID = T2.PERSON_ID AND T1.AR_MONTH = TO_CHAR(ADD_MONTHS(VAR_DATE, -1), 'YYYYMM'))
          WHEN MATCHED THEN
            UPDATE
               SET T1.USE_TX   = T1.USE_TX - T2.LEAVE_TX, 
                   T1.LEAVE_TX = T1.LEAVE_TX + T2.LEAVE_TX,
                   T1.UPDATE_DATE = SYSDATE
          WHEN NOT MATCHED THEN
            INSERT
              (SEQ,
               CPNY_ID,
               EMPID,
               PERSON_ID,
               AR_MONTH,
               TOTAL_TX,
               USE_TX,
               LEAVE_TX)
            VALUES
              (AR_EMP_TX_SEQ.NEXTVAL,
               T2.CPNY_ID,
               T2.EMPID,
               T2.PERSON_ID,
               TO_CHAR(ADD_MONTHS(VAR_DATE, -1), 'YYYYMM'),
               0,
               0 - T2.LEAVE_TX,
               T2.LEAVE_TX);
               
              --更新负数到下个月已使用,更新上个月的，即 刚结束的这个月
          MERGE INTO AR_TX_EMP T1
          USING (SELECT AR.LEAVE_TX, AR.PERSON_ID, AR.EMPID, AR.CPNY_ID
                   FROM AR_TX_EMP AR
                  WHERE AR.AR_MONTH =
                        TO_CHAR(ADD_MONTHS(VAR_DATE, -1),
                                'YYYYMM')
                    AND CPNY_ID IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID
                    AND AR.LEAVE_TX < 0) T2 
          ON (T1.PERSON_ID = T2.PERSON_ID AND T1.AR_MONTH = TO_CHAR(VAR_DATE, 'YYYYMM'))
          WHEN MATCHED THEN
            UPDATE
               SET T1.USE_TX   = T1.USE_TX - T2.LEAVE_TX, 
                   T1.LEAVE_TX = T1.LEAVE_TX + T2.LEAVE_TX,
                   T1.UPDATE_DATE = SYSDATE
          WHEN NOT MATCHED THEN
            INSERT
              (SEQ,
               CPNY_ID,
               EMPID,
               PERSON_ID,
               AR_MONTH,
               TOTAL_TX,
               USE_TX,
               LEAVE_TX)
            VALUES
              (AR_EMP_TX_SEQ.NEXTVAL,
               T2.CPNY_ID,
               T2.EMPID,
               T2.PERSON_ID,
               TO_CHAR(VAR_DATE, 'YYYYMM'),
               0,
               0 - T2.LEAVE_TX,
               T2.LEAVE_TX);   
               
          --更新清除调休数,只需要更新到期月就可以，这里多更了之前的一个月，防止跨月申请
          UPDATE AR_TX_EMP TX
             SET TX.CLEAN_TX = CASE   
                                 WHEN TX.LEAVE_TX >= 0 THEN
                                  TX.LEAVE_TX
                                 ELSE
                                  0
                               END,
                 TX.UPDATE_DATE = SYSDATE
           WHERE TX.AR_MONTH =
                 TO_CHAR(ADD_MONTHS(SYSDATE,-3), 'YYYYMM')
             AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;
             
          UPDATE AR_TX_EMP TX
             SET TX.CLEAN_TX = CASE   
                                 WHEN TX.LEAVE_TX >= 0 THEN
                                  TX.LEAVE_TX
                                 ELSE
                                  0
                               END,
                 TX.UPDATE_DATE = SYSDATE
           WHERE TX.AR_MONTH =
                 TO_CHAR(ADD_MONTHS(SYSDATE,-4), 'YYYYMM')
             AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;
          --更新剩余调休数
          UPDATE AR_TX_EMP TX
             SET TX.LEAVE_TX = CASE
                                 WHEN TX.LEAVE_TX >= 0 THEN
                                  TX.LEAVE_TX
                                 ELSE
                                  0
                               END,
                 TX.UPDATE_DATE = SYSDATE
           WHERE TX.AR_MONTH =
                 TO_CHAR(ADD_MONTHS(VAR_DATE, -2), 'YYYYMM')
             AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;  
              
              --更新使用调休数
          UPDATE AR_TX_EMP TX
             SET TX.USE_TX = CASE
                                 WHEN TX.USE_TX >= TX.TOTAL_TX THEN
                                  TX.TOTAL_TX
                                 ELSE
                                   TX.USE_TX
                               END,
                 TX.UPDATE_DATE = SYSDATE
           WHERE TX.AR_MONTH =
                 TO_CHAR(ADD_MONTHS(VAR_DATE, -2), 'YYYYMM')
             AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;  
             
          --更新剩余调休数,VAR_DATE,
          UPDATE AR_TX_EMP TX
             SET TX.LEAVE_TX = CASE
                                 WHEN TX.LEAVE_TX >= 0 THEN
                                  TX.LEAVE_TX
                                 ELSE
                                  0
                               END,
                 TX.UPDATE_DATE = SYSDATE
           WHERE TX.AR_MONTH =
                 TO_CHAR(ADD_MONTHS(VAR_DATE, -1), 'YYYYMM')
             AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;  
              
              --更新使用调休数,VAR_DATE,
          UPDATE AR_TX_EMP TX
             SET TX.USE_TX = CASE
                                 WHEN TX.USE_TX >= TX.TOTAL_TX THEN
                                  TX.TOTAL_TX
                                 ELSE
                                   TX.USE_TX
                               END,
                 TX.UPDATE_DATE = SYSDATE
           WHERE TX.AR_MONTH =
                 TO_CHAR(ADD_MONTHS(VAR_DATE, -1), 'YYYYMM')
             AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;  
             
          --更新剩余调休数,ADD_MONTHS(SYSDATE, -2),chenchao
          UPDATE AR_TX_EMP TX
             SET TX.LEAVE_TX = CASE
                                 WHEN TX.LEAVE_TX >= 0 THEN
                                  TX.LEAVE_TX
                                 ELSE
                                  0
                               END,
                 TX.UPDATE_DATE = SYSDATE
           WHERE TX.AR_MONTH =
                 TO_CHAR(VAR_DATE, 'YYYYMM')
             AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;  
              
              --更新使用调休数,ADD_MONTHS(SYSDATE, -2),chenchao
          UPDATE AR_TX_EMP TX
             SET TX.USE_TX = CASE
                                 WHEN TX.USE_TX >= TX.TOTAL_TX THEN
                                  TX.TOTAL_TX
                                 ELSE
                                   TX.USE_TX
                               END,
                 TX.UPDATE_DATE = SYSDATE
           WHERE TX.AR_MONTH =
                 TO_CHAR(VAR_DATE, 'YYYYMM')
             AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID; 
      ------------------------------------------------------------------------------------------------------
          COMMIT;
      END IF ;
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(SQLCODE || '--ERROR: PR_CLEAN_AR_TX_TSTO -- ' ||
                           SQLERRM);
end PR_CLEAN_AR_TX_LGEHN_AFFIRM;
------调休取消清算
procedure PR_CLEAN_AR_TX_LGEHN_DE_AFFIRM  (IN_DATE_STR  VARCHAR2,
                                        IN_PERSON_ID VARCHAR2,
                                        IN_TX_USE    VARCHAR2) IS
     VAR_DATE        DATE := TO_DATE(IN_DATE_STR,'YYYY.MM.DD'); 

BEGIN     
     IF TO_CHAR(VAR_DATE,'YYYYMM')  <> TO_CHAR(sysdate,'YYYYMM')  THEN

          --更新当月的调休月的剩余及清算
          MERGE INTO AR_TX_EMP T1
          USING (SELECT PERSON_ID, IN_TX_USE TIAOXIU_HOURS, CPNY_ID, EMPID
                   FROM HR_EMPLOYEE AR
                  WHERE IN_TX_USE  > 0  AND PERSON_ID = IN_PERSON_ID 
                  AND AR.CPNY_ID IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')) T2
          ON (T1.PERSON_ID = T2.PERSON_ID AND T1.AR_MONTH = TO_CHAR(VAR_DATE, 'YYYYMM'))
          WHEN MATCHED THEN  
            UPDATE
               SET  T1.USE_TX   = T1.USE_TX - T2.TIAOXIU_HOURS,  
                    T1.LEAVE_TX = T1.LEAVE_TX + T2.TIAOXIU_HOURS,
                    T1.UPDATE_DATE = SYSDATE
          WHEN NOT MATCHED THEN
            INSERT
              (SEQ,
               CPNY_ID,
               EMPID,
               PERSON_ID,
               AR_MONTH,
               TOTAL_TX,
               USE_TX,
               LEAVE_TX)
            VALUES
              (AR_EMP_TX_SEQ.NEXTVAL,
               T2.CPNY_ID,
               T2.EMPID,
               T2.PERSON_ID,
               TO_CHAR(VAR_DATE, 'YYYYMM'),
               0,
               T2.TIAOXIU_HOURS,
               0 - T2.TIAOXIU_HOURS);
           --更新负数到上个月已使用
          MERGE INTO AR_TX_EMP T1
          USING (SELECT AR.TOTAL_TX,AR.LEAVE_TX,AR.USE_TX, AR.PERSON_ID, AR.EMPID, AR.CPNY_ID
                   FROM AR_TX_EMP AR
                  WHERE AR.AR_MONTH =
                        TO_CHAR(VAR_DATE,'YYYYMM')
                    AND CPNY_ID IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID
                    AND AR.USE_TX < 0) T2
          ON (T1.PERSON_ID = T2.PERSON_ID AND T1.AR_MONTH = TO_CHAR(ADD_MONTHS(VAR_DATE, -1), 'YYYYMM'))
          WHEN MATCHED THEN
            UPDATE
               SET T1.USE_TX   = T1.USE_TX + T2.USE_TX, 
                   T1.LEAVE_TX = (T2.LEAVE_TX - T2.TOTAL_TX) + T1.LEAVE_TX,
                   T1.UPDATE_DATE = SYSDATE
          WHEN NOT MATCHED THEN
            INSERT
              (SEQ,
               CPNY_ID,
               EMPID,
               PERSON_ID,
               AR_MONTH,
               TOTAL_TX,
               USE_TX,
               LEAVE_TX)
            VALUES
              (AR_EMP_TX_SEQ.NEXTVAL,
               T2.CPNY_ID,
               T2.EMPID,
               T2.PERSON_ID,
               TO_CHAR(VAR_DATE, 'YYYYMM'),
               0,
               0 - T2.LEAVE_TX,
               T2.LEAVE_TX);
               
              --更新负数到下个月已使用,更新上个月的，即 刚结束的这个月
          MERGE INTO AR_TX_EMP T1
          USING (SELECT AR.TOTAL_TX,AR.LEAVE_TX,AR.USE_TX, AR.PERSON_ID, AR.EMPID, AR.CPNY_ID
                   FROM AR_TX_EMP AR
                  WHERE AR.AR_MONTH =
                        TO_CHAR(ADD_MONTHS(VAR_DATE, -1),
                                'YYYYMM')
                    AND CPNY_ID IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID
                    AND AR.USE_TX < 0) T2 
          ON (T1.PERSON_ID = T2.PERSON_ID AND T1.AR_MONTH = TO_CHAR(ADD_MONTHS(VAR_DATE, -2), 'YYYYMM'))
          WHEN MATCHED THEN
            UPDATE
               SET T1.USE_TX   =  T1.USE_TX + T2.USE_TX, 
                   T1.LEAVE_TX = (T2.LEAVE_TX - T2.TOTAL_TX) + T1.LEAVE_TX,
                   T1.UPDATE_DATE = SYSDATE
          WHEN NOT MATCHED THEN
            INSERT
              (SEQ,
               CPNY_ID,
               EMPID,
               PERSON_ID,
               AR_MONTH,
               TOTAL_TX,
               USE_TX,
               LEAVE_TX)
            VALUES
              (AR_EMP_TX_SEQ.NEXTVAL,
               T2.CPNY_ID,
               T2.EMPID,
               T2.PERSON_ID,
               TO_CHAR(ADD_MONTHS(VAR_DATE, -1), 'YYYYMM'),
               0,
               0 - T2.LEAVE_TX,
               T2.LEAVE_TX);   
               
          --更新剩余调休数
          UPDATE AR_TX_EMP TX
             SET TX.LEAVE_TX = CASE   
                                 WHEN TX.LEAVE_TX >= TX.TOTAL_TX THEN
                                  TX.TOTAL_TX
                                 ELSE
                                  TX.LEAVE_TX
                               END,
                 TX.UPDATE_DATE = SYSDATE
           WHERE TX.AR_MONTH =
                 TO_CHAR(ADD_MONTHS(VAR_DATE, -2), 'YYYYMM')
             AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;  
              
           --更新清除调休数
          UPDATE AR_TX_EMP TX
             SET TX.CLEAN_TX = CASE   
                                 WHEN TX.LEAVE_TX >= 0 THEN
                                  TX.LEAVE_TX
                                 ELSE
                                  0
                               END,
                 TX.UPDATE_DATE = SYSDATE
           WHERE TX.AR_MONTH =
                 TO_CHAR(ADD_MONTHS(VAR_DATE, -2), 'YYYYMM')
             AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID; 
            
              --更新使用调休数
          UPDATE AR_TX_EMP TX
             SET TX.USE_TX = CASE
                                 WHEN TX.USE_TX < 0 THEN
                                   0
                                 ELSE
                                   TX.USE_TX
                               END,
                 TX.UPDATE_DATE = SYSDATE
           WHERE TX.AR_MONTH =
                 TO_CHAR(ADD_MONTHS(VAR_DATE, -2), 'YYYYMM')
             AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;  
             
      ---------------------------更新清除调休数,ADD_MONTHS(VAR_DATE, -1)

          --更新剩余调休数,VAR_DATE,
          UPDATE AR_TX_EMP TX
             SET TX.LEAVE_TX = CASE   
                                 WHEN TX.LEAVE_TX >= TX.TOTAL_TX THEN
                                  TX.TOTAL_TX
                                 ELSE
                                  TX.LEAVE_TX
                               END,
                 TX.UPDATE_DATE = SYSDATE
           WHERE TX.AR_MONTH =
                 TO_CHAR(ADD_MONTHS(VAR_DATE, -1), 'YYYYMM')
             AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;  
          
           UPDATE AR_TX_EMP TX
             SET TX.CLEAN_TX = CASE   
                                 WHEN TX.LEAVE_TX >= 0 THEN
                                  TX.LEAVE_TX
                                 ELSE
                                  0
                               END,
                 TX.UPDATE_DATE = SYSDATE
           WHERE TX.AR_MONTH =
                 TO_CHAR(ADD_MONTHS(VAR_DATE, -1), 'YYYYMM')
             AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;
          
              --更新使用调休数,VAR_DATE,
          UPDATE AR_TX_EMP TX
             SET TX.USE_TX = CASE
                                 WHEN TX.USE_TX < 0 THEN
                                  0
                                 ELSE
                                   TX.USE_TX
                               END,
                 TX.UPDATE_DATE = SYSDATE
           WHERE TX.AR_MONTH =
                 TO_CHAR(ADD_MONTHS(VAR_DATE, -1), 'YYYYMM')
             AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;  
             
             
      ---------------------------更新清除调休数,VAR_DATE 

          --更新剩余调休数,ADD_MONTHS(SYSDATE, -2),chenchao
          UPDATE AR_TX_EMP TX
             SET TX.LEAVE_TX = CASE   
                                 WHEN TX.LEAVE_TX >= TX.TOTAL_TX THEN
                                  TX.TOTAL_TX
                                 ELSE
                                  TX.LEAVE_TX
                               END,
                 TX.UPDATE_DATE = SYSDATE
           WHERE TX.AR_MONTH =
                 TO_CHAR(VAR_DATE, 'YYYYMM')
             AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;  
              
           UPDATE AR_TX_EMP TX
             SET TX.CLEAN_TX = CASE   
                                 WHEN TX.LEAVE_TX >= 0 THEN
                                  TX.LEAVE_TX
                                 ELSE
                                  0
                               END,
                 TX.UPDATE_DATE = SYSDATE
           WHERE TX.AR_MONTH =
                 TO_CHAR(VAR_DATE, 'YYYYMM')
             AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;   
          
              --更新使用调休数,ADD_MONTHS(SYSDATE, -2),chenchao
          UPDATE AR_TX_EMP TX
             SET TX.USE_TX = CASE
                                 WHEN TX.USE_TX < 0 THEN
                                  0
                                 ELSE
                                   TX.USE_TX
                               END,
                 TX.UPDATE_DATE = SYSDATE
           WHERE TX.AR_MONTH =
                 TO_CHAR(VAR_DATE, 'YYYYMM')
             AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID; 
      ------------------------------------------------------------------------------------------------------       
          --更新剩余调休数
          UPDATE AR_TX_EMP TX
             SET TX.update_date =  SYSDATE 
           WHERE TX.AR_MONTH = TO_CHAR(VAR_DATE, 'YYYYMM')
             AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;  
          COMMIT;
      END IF ;

  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(SQLCODE || '--ERROR: PR_CLEAN_AR_TX_LGEHN_DELETE_AFFIRM -- ' ||
                           SQLERRM);
end PR_CLEAN_AR_TX_LGEHN_DE_AFFIRM;

END PKG_AFFIRM_EMAIL;
/

