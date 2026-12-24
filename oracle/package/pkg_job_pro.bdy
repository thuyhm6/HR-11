CREATE OR REPLACE PACKAGE BODY "PKG_JOB_PRO" IS
  /******************************************************************************
     NAME:       PKG_JOB_PRO
     PURPOSE:    定时任务
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-11-10    weizhengchen       1. Created this package body.
  /******************************************************************************/

  /************************
  部门最终管理
  *************************/
  procedure PR_GENERATION_DEPT_INFO IS
  BEGIN
    INSERT INTO AR_DEPARTMENT_MANAGE
      (MANAGE_NO,
       CPNY_ID,
       DEPT_NO,
       DEPT_NAME,
       PARENT_DEPT_NO,
       LOCK_DATE,
       LOCK_ATTEN_FLAG,
       LOCK_ATTEN_EX_FLAG,
       LOCK_OT_FLAG,
       LOCK_OT_LIMIT_FLAG,
       AFFIRM_FLAG,
       CREATE_DATE,
       CREATED_BY,
       CREATED_IP,
       UPDATE_DATE,
       UPDATED_BY,
       UPDATED_IP,
       ACTIVITY,
       ORDERNO,
       REMARK)
      SELECT AR_DEPARTMENT_MANAGE_SEQ.NEXTVAL,
             HRD.CPNY_ID,
             HRD.DEPTNO,
             HRD.ORG_NAME_LOCAL,
             HRD.PARENT_DEPT_NO,
             TO_CHAR(SYSDATE, 'YYYY-MM-DD'),
             0,
             0,
             0,
             0,
             0,
             SYSDATE,
             'AUTO GENERATION',
             sys_context('userenv', 'ip_address'),
             SYSDATE,
             'AUTO GENERATION',
             sys_context('userenv', 'ip_address'),
             1,
             ORDERNO,
             'JOB AUTO GENERATION'
        FROM HR_DEPARTMENT HRD
       WHERE NOT EXISTS
       (SELECT 1
                FROM AR_DEPARTMENT_MANAGE AR
               WHERE AR.DEPT_NO = HRD.DEPTNO
                 AND AR.LOCK_DATE = TO_CHAR(SYSDATE, 'YYYY-MM-DD'));
    PR_LOG_INFO('ALL', '部门最终管理数据初始化', '执行成功', '');
    COMMIT;
    --生成完成后解锁前天考勤加班
    --PR_UNLOCK_YESTERDAY;
  EXCEPTION
    WHEN OTHERS THEN
      PR_LOG_INFO('ALL',
                  '部门最终管理数据初始化',
                  '执行失败',
                  SQLCODE ||
                  '--ERROR: PKG_JOB_PRO.PR_GENERATION_DEPT_INFO -- ' ||
                  SQLERRM);
      ROLLBACK;
  END;

  /************************
  锁定前日考勤加班15:00
  *************************/
  procedure PR_LOCK_YESTERDAY IS
  BEGIN
    UPDATE AR_DEPARTMENT_MANAGE ARD
       SET ARD.LOCK_ATTEN_FLAG = 1,
           ARD.LOCK_OT_FLAG    = 1,
           ARD.LOCK_ATTEN_NIGHT_FLAG = 1,
           ARD.LOCK_OT_NIGHT_FLAG    = 1,
           ARD.AFFIRM_FLAG    = 1,
           ARD.UPDATE_DATE     = SYSDATE,
           ARD.UPDATED_BY      = 'JOB',
           ARD.UPDATED_IP      = sys_context('userenv', 'ip_address')
     WHERE ARD.LOCK_DATE = TO_CHAR(SYSDATE - 1, 'YYYY-MM-DD')
       AND ARD.CPNY_ID = 'HTSV';
    PR_LOG_INFO('ALL', '锁定前日考勤加班', '执行成功', '');
    COMMIT;
    --然后周末和节假日回来上班的第一天的15点 把周末或者节假日的前一天 
    --加上 周末和节假日期间的 内务加班申请(ar_detail的APPLY_LOCK)再锁上
       
    UPDATE AR_DEPARTMENT_MANAGE ARD
       SET ARD.LOCK_ATTEN_FLAG = 1,
           ARD.LOCK_OT_FLAG    = 1,
           ARD.LOCK_ATTEN_NIGHT_FLAG = 1,
           ARD.LOCK_OT_NIGHT_FLAG    = 1,
           ARD.AFFIRM_FLAG    = 1,
           ARD.UPDATE_DATE     = SYSDATE,
           ARD.UPDATED_BY      = 'JOB',
           ARD.UPDATED_IP      = sys_context('userenv', 'ip_address')
     WHERE ARD.LOCK_DATE < TO_CHAR(SYSDATE, 'YYYY-MM-DD')
     AND ARD.LOCK_DATE >= (SELECT TO_CHAR(MAX(T.DDATE),'YYYY-MM-DD')
                                  FROM AR_CALENDER T
                                 WHERE T.CPNY_ID = 'HTSV'
                                   AND T.TYPEID = 1440
                                   AND T.DDATE_STR < TO_CHAR(SYSDATE, 'YYYY/MM/DD'))
       AND ARD.CPNY_ID = 'HTSV';
    /* 2018/01/25 注释   
    UPDATE AR_DETAIL_TSTO_APPLY ADTA
       SET ADTA.APPLY_LOCK = 1,
           ADTA.CONFIRM_FLAG = 1
     WHERE ADTA.AR_DATE_STR < TO_CHAR(SYSDATE, 'YYYY/MM/DD')
       AND ADTA.AR_DATE_STR >= (SELECT MAX(T.DDATE_STR)
                                  FROM AR_CALENDER T
                                 WHERE T.CPNY_ID = 'TSTO'
                                   AND T.TYPEID = 1440
                                   AND T.DDATE_STR < TO_CHAR(SYSDATE, 'YYYY/MM/DD'));*/
       --AND ADTA.GROUP_ID NOT IN ('400228','400229','400226');
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      PR_LOG_INFO('ALL',
                  '锁定前日考勤加班',
                  '执行失败',
                  SQLCODE || '--ERROR: PKG_JOB_PRO.PR_LOCK_YESTERDAY -- ' ||
                  SQLERRM);
      ROLLBACK;
  END;
  
  /************************
  锁定今日考勤加班15:00
  *************************/
  procedure PR_LOCK_TODAY IS
  BEGIN
    IF TO_CHAR(SYSDATE, 'HH24') = '15' THEN 
      UPDATE AR_DEPARTMENT_MANAGE ARD
         SET ARD.LOCK_ATTEN_FLAG = 1,
             ARD.LOCK_OT_FLAG    = 1,
             ARD.AFFIRM_FLAG    = 1,
             ARD.UPDATE_DATE     = SYSDATE,
             ARD.UPDATED_BY      = 'JOB',
             ARD.UPDATED_IP      = sys_context('userenv', 'ip_address')
       WHERE (ARD.LOCK_DATE = TO_CHAR(SYSDATE, 'YYYY-MM-DD') OR ARD.LOCK_DATE = TO_CHAR(SYSDATE - 1, 'YYYY-MM-DD'))
         --AND ARD.DEPT_NO NOT IN ('D11EV140','D11EV150','D11EV640')
         AND ARD.CPNY_ID = 'HTSV';
      PR_LOG_INFO('ALL', '锁定当日考勤加班', '执行成功', '');
      
      
      UPDATE AR_DEPARTMENT_MANAGE ARD
         SET ARD.LOCK_ATTEN_EX_FLAG = 1,
             ARD.UPDATE_DATE     = SYSDATE,
             ARD.UPDATED_BY      = 'JOB',
             ARD.UPDATED_IP      = sys_context('userenv', 'ip_address')
       WHERE GET_AR_DATETYPE('11111111',TO_CHAR(SYSDATE,'YYYY/MM/DD'), 'HTSV') = '1440'
         AND ARD.CPNY_ID = 'HTSV'
         AND ARD.LOCK_DATE = (SELECT TO_CHAR(MAX(T.DDATE),'YYYY-MM-DD')
                                    FROM AR_CALENDER T
                                   WHERE T.CPNY_ID = 'HTSV'
                                     AND T.TYPEID = 1440
                                     AND T.DDATE_STR < TO_CHAR(SYSDATE, 'YYYY/MM/DD'));
                                     
      ELSIF TO_CHAR(SYSDATE, 'HH24') = '03' THEN
        UPDATE AR_DEPARTMENT_MANAGE ARD
         SET ARD.LOCK_ATTEN_NIGHT_FLAG = 1,
             ARD.LOCK_OT_NIGHT_FLAG    = 1,
             ARD.AFFIRM_FLAG    = 1,
             ARD.UPDATE_DATE     = SYSDATE,
             ARD.UPDATED_BY      = 'JOB',
             ARD.UPDATED_IP      = sys_context('userenv', 'ip_address')
       WHERE (ARD.LOCK_DATE = TO_CHAR(SYSDATE-1, 'YYYY-MM-DD') OR ARD.LOCK_DATE = TO_CHAR(SYSDATE - 2, 'YYYY-MM-DD'))
         --AND ARD.DEPT_NO NOT IN ('D11EV140','D11EV150','D11EV640')
         AND ARD.CPNY_ID = 'HTSV';
      PR_LOG_INFO('ALL', '锁定当日考勤加班', '执行成功', '');
      
      
      UPDATE AR_DEPARTMENT_MANAGE ARD
         SET ARD.LOCK_ATTEN_EX_NIGHT_FLAG = 1,
             ARD.UPDATE_DATE     = SYSDATE,
             ARD.UPDATED_BY      = 'JOB',
             ARD.UPDATED_IP      = sys_context('userenv', 'ip_address')
       WHERE GET_AR_DATETYPE('11111111',TO_CHAR(SYSDATE-1,'YYYY/MM/DD'), 'HTSV') = '1440'
         AND ARD.CPNY_ID = 'HTSV'
         AND ARD.LOCK_DATE = (SELECT TO_CHAR(MAX(T.DDATE),'YYYY-MM-DD')
                                    FROM AR_CALENDER T
                                   WHERE T.CPNY_ID = 'HTSV'
                                     AND T.TYPEID = 1440
                                     AND T.DDATE_STR < TO_CHAR(SYSDATE-1, 'YYYY/MM/DD'));
      END IF;
    PR_LOG_INFO('ALL', '锁定前日考勤异常申请', '执行成功', '');
    COMMIT;
    --然后周末和节假日回来上班的第一天的15点 把周末或者节假日的前一天 
    --加上 周末和节假日期间的 内务加班申请(ar_detail的APPLY_LOCK)再锁上
       
    
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      PR_LOG_INFO('ALL',
                  '锁定当日考勤加班和前日考勤异常',
                  '执行失败',
                  SQLCODE || '--ERROR: PKG_JOB_PRO.PR_LOCK_TODAY -- ' ||
                  SQLERRM);
      ROLLBACK;
  END;
  
  /************************
  锁定今日考勤00:00 AND 12:00
  *************************/
  procedure PR_LOCK_TODAY_ATT IS
  BEGIN
    IF TO_CHAR(SYSDATE, 'HH24') = '09' THEN
    UPDATE AR_DEPARTMENT_MANAGE ARD
       SET --ARD.LOCK_ATTEN_FLAG = 1,
           ARD.LOCK_ATTEN_ANNUAL_FLAG = 1,
           --ARD.LOCK_OT_FLAG    = 1,
           --ARD.AFFIRM_FLAG    = 1,
           ARD.UPDATE_DATE     = SYSDATE,
           ARD.UPDATED_BY      = 'JOB',
           ARD.UPDATED_IP      = sys_context('userenv', 'ip_address')
     WHERE ARD.LOCK_DATE < TO_CHAR(SYSDATE - 1, 'YYYY-MM-DD')
       --AND ARD.DEPT_NO NOT IN ('D11EV140','D11EV150','D11EV640')
       AND ARD.CPNY_ID = 'HTSV';
       
    UPDATE AR_DEPARTMENT_MANAGE ARD
       SET ARD.LOCK_ATTEN_FLAG = 1,
           ARD.LOCK_ATTEN_ANNUAL_FLAG = 1,
           ARD.AFFIRM_FLAG    = 1,
           ARD.UPDATE_DATE     = SYSDATE,
           ARD.UPDATED_BY      = 'JOB',
           ARD.UPDATED_IP      = sys_context('userenv', 'ip_address')
     WHERE ARD.LOCK_DATE = TO_CHAR(SYSDATE, 'YYYY-MM-DD')
       --AND ARD.DEPT_NO NOT IN ('D11EV140','D11EV150','D11EV640')
       AND ARD.CPNY_ID = 'HTSV';
    
    ELSIF TO_CHAR(SYSDATE, 'HH24') = '21' THEN
      UPDATE AR_DEPARTMENT_MANAGE ARD
       SET ARD.LOCK_ATTEN_ANNUAL_NIGHT_FLAG = 1,
           ARD.UPDATE_DATE     = SYSDATE,
           ARD.UPDATED_BY      = 'JOB',
           ARD.UPDATED_IP      = sys_context('userenv', 'ip_address')
     WHERE ARD.LOCK_DATE < TO_CHAR(SYSDATE - 1, 'YYYY-MM-DD')
       --AND ARD.DEPT_NO NOT IN ('D11EV140','D11EV150','D11EV640')
       AND ARD.CPNY_ID = 'HTSV';
       
    UPDATE AR_DEPARTMENT_MANAGE ARD
       SET ARD.LOCK_ATTEN_NIGHT_FLAG = 1,
           ARD.LOCK_ATTEN_ANNUAL_NIGHT_FLAG = 1,
           ARD.AFFIRM_FLAG    = 1,
           ARD.UPDATE_DATE     = SYSDATE,
           ARD.UPDATED_BY      = 'JOB',
           ARD.UPDATED_IP      = sys_context('userenv', 'ip_address')
     WHERE ARD.LOCK_DATE = TO_CHAR(SYSDATE, 'YYYY-MM-DD')
       --AND ARD.DEPT_NO NOT IN ('D11EV140','D11EV150','D11EV640')
       AND ARD.CPNY_ID = 'HTSV';
    END IF;
    PR_LOG_INFO('ALL', '锁定当日考勤加班', '执行成功', '');
    
    
    COMMIT;
    
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      PR_LOG_INFO('ALL',
                  '锁定当日考勤加班和前日考勤异常',
                  '执行失败',
                  SQLCODE || '--ERROR: PKG_JOB_PRO.PR_LOCK_TODAY_ATT -- ' ||
                  SQLERRM);
      ROLLBACK;
  END;

  /************************
  解锁前日当日加班00:00
  *************************/
  PROCEDURE PR_UNLOCK_YESTERDAY IS
  BEGIN
    UPDATE AR_DEPARTMENT_MANAGE ARD
       SET ARD.LOCK_OT_FLAG    = 0,
           ARD.LOCK_OT_NIGHT_FLAG    = 0,
           ARD.UPDATE_DATE     = SYSDATE,
           ARD.UPDATED_BY      = 'JOB',
           ARD.UPDATED_IP      = sys_context('userenv', 'ip_address')
     WHERE ARD.LOCK_DATE = TO_CHAR(SYSDATE - 1, 'YYYY-MM-DD')
       AND ARD.CPNY_ID = 'HTSV';
    COMMIT;
    PR_LOG_INFO('ALL', '解锁前日加班', '执行成功', '');
    --周末和节假日回来上班的第一天的00点 把周末或者节假日的前一天 
    --加上 周末和节假日期间的 内务加班申请(ar_detail的APPLY_LOCK)解锁
    UPDATE AR_DEPARTMENT_MANAGE ARD
       SET ARD.LOCK_OT_FLAG    = 0,
           ARD.LOCK_OT_NIGHT_FLAG    = 0,
           ARD.UPDATE_DATE     = SYSDATE,
           ARD.UPDATED_BY      = 'JOB',
           ARD.UPDATED_IP      = sys_context('userenv', 'ip_address')
     WHERE ARD.LOCK_DATE < TO_CHAR(SYSDATE, 'YYYY-MM-DD')
     AND ARD.LOCK_DATE >=(SELECT TO_CHAR(MAX(T.DDATE),'YYYY-MM-DD') NEXT_WORKDAY
                                  FROM AR_CALENDER T
                                 WHERE T.CPNY_ID = 'HTSV'
                                   AND T.TYPEID = 1440
                                   AND T.DDATE_STR < TO_CHAR(SYSDATE, 'YYYY/MM/DD'))
       AND ARD.CPNY_ID = 'HTSV';
    
    /* LIPENG  2018/01/25 注释
    UPDATE AR_DETAIL_TSTO_APPLY ADTA
       SET ADTA.APPLY_LOCK = 0,
           ADTA.CONFIRM_FLAG = 0
     WHERE ADTA.AR_DATE_STR < TO_CHAR(SYSDATE, 'YYYY/MM/DD')
       AND ADTA.AR_DATE_STR >= (SELECT MAX(T.DDATE_STR) NEXT_WORKDAY
                                  FROM AR_CALENDER T
                                 WHERE T.CPNY_ID = 'TSTO'
                                   AND T.TYPEID = 1440
                                   AND T.DDATE_STR < TO_CHAR(SYSDATE, 'YYYY/MM/DD'));*/
      -- AND ADTA.GROUP_ID NOT IN ('400228','400229','400226')
      
    /*UPDATE AR_DEPARTMENT_MANAGE ARD
         SET ARD.LOCK_OT_FLAG    = 0,
             ARD.UPDATE_DATE     = SYSDATE,
             ARD.UPDATED_BY      = 'JOB',
             ARD.UPDATED_IP      = sys_context('userenv', 'ip_address')
       WHERE ARD.LOCK_DATE = TO_CHAR(SYSDATE , 'YYYY-MM-DD')
         AND ARD.CPNY_ID = 'TSTO';
      COMMIT;
      PR_LOG_INFO('ALL', '解锁当日加班', '执行成功', '');
      --TSTO要求只能申请当日加班，次日及以后的加班只能到那一天解锁后才能操作
      --没找到合适的地方 就这里执行吧
      UPDATE AR_DETAIL_TSTO_APPLY ADTA
         SET ADTA.APPLY_LOCK = 1
       WHERE ADTA.AR_DATE_STR > TO_CHAR(SYSDATE , 'YYYY/MM/DD')
         AND ADTA.ITEM_NO IN ('141444', '141445', '141446', '141452') ;
      COMMIT;
      PR_LOG_INFO('ALL', '锁定今日以后的加班', '执行成功', '');*/
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      PR_LOG_INFO('ALL',
                  '解锁前日当日加班',
                  '执行失败',
                  SQLCODE || '--ERROR: PKG_JOB_PRO.PR_LOCK_YESTERDAY -- ' ||
                  SQLERRM);
      ROLLBACK;
  END;
  
  
  /************************
  每天12点自动否决待审批信息
  *************************/
  PROCEDURE PR_APPROVAL_VETO IS
  
  V_RET VARCHAR2(1000);
  --查询所有待审批信息
  CURSOR CUR_AFFIRM_EMAIL IS
  --2018/10/03 hms HTSV考勤担当要求只自动否决加班的
          /*SELECT EM.SEQ,
                 EM.APPLY_NO,
                 EM.APPLY_TYPE,
                 EM.APPLY_FLAG,
                 EM.AFFIRM_TYPE,
                 EM.AFFIRM_LEVEL,
                 TO_CHAR(TB.APPLY_TIME,'YYYY-MM-DD') APPLY_TIME
            FROM SY_AFFIRM_EMAIL EM,ESS_LEAVE_APPLY_TB TB
           WHERE EM.APPLY_NO = TB.APPLY_NO
             AND EM.ACTIVITY = 0
             AND EM.APPLY_AFFIRM_FLAG NOT IN ('14014310','14014309','14014308')
             AND TO_CHAR(TB.APPLY_TIME,'YYYY/MM/DD') >= (SELECT DDATE_STR
                                                           FROM (SELECT *
                                                                   FROM AR_CALENDER
                                                                  WHERE CPNY_ID = 'HTSV'
                                                                    AND DDATE_STR < TO_CHAR(SYSDATE, 'YYYY/MM/DD')
                                                                    AND TYPEID = '1440'
                                                                  ORDER BY DDATE_STR DESC)
                                                          WHERE ROWNUM = 1)
             AND TO_CHAR(TB.APPLY_TIME,'YYYY/MM/DD') < (SELECT DDATE_STR
                                                          FROM (SELECT *
                                                                  FROM AR_CALENDER
                                                                 WHERE CPNY_ID = 'HTSV'
                                                                   AND DDATE_STR >= TO_CHAR(SYSDATE, 'YYYY/MM/DD')
                                                                   AND TYPEID = '1440'
                                                                 ORDER BY DDATE_STR)
                                                         WHERE ROWNUM = 1)
             AND TO_CHAR(SYSDATE,'YYYY/MM/DD') = (SELECT DDATE_STR
                                                    FROM (SELECT *
                                                            FROM AR_CALENDER
                                                           WHERE CPNY_ID = 'HTSV'
                                                             AND DDATE_STR >= TO_CHAR(SYSDATE, 'YYYY/MM/DD')
                                                             AND TYPEID = '1440'
                                                           ORDER BY DDATE_STR)
                                                   WHERE ROWNUM = 1)
             UNION ALL
          SELECT EM.SEQ,
                 EM.APPLY_NO,
                 EM.APPLY_TYPE,
                 EM.APPLY_FLAG,
                 EM.AFFIRM_TYPE,
                 EM.AFFIRM_LEVEL,
                 TO_CHAR(CARD.APPLY_TIME,'YYYY-MM-DD') APPLY_TIME
            FROM SY_AFFIRM_EMAIL EM,ESS_CARD_APPLY_TB CARD
           WHERE EM.APPLY_NO = CARD.APPLY_NO
             AND EM.ACTIVITY = 0
             AND EM.APPLY_AFFIRM_FLAG NOT IN ('14014310','14014309','14014308')
             AND TO_CHAR(CARD.APPLY_TIME,'YYYY/MM/DD') >= (SELECT DDATE_STR
                                                             FROM (SELECT *
                                                                     FROM AR_CALENDER
                                                                    WHERE CPNY_ID = 'HTSV'
                                                                      AND DDATE_STR < TO_CHAR(SYSDATE, 'YYYY/MM/DD')
                                                                      AND TYPEID = '1440'
                                                                    ORDER BY DDATE_STR DESC)
                                                            WHERE ROWNUM = 1)
             AND TO_CHAR(CARD.APPLY_TIME,'YYYY/MM/DD') < (SELECT DDATE_STR
                                                            FROM (SELECT *
                                                                    FROM AR_CALENDER
                                                                   WHERE CPNY_ID = 'HTSV'
                                                                     AND DDATE_STR >= TO_CHAR(SYSDATE, 'YYYY/MM/DD')
                                                                     AND TYPEID = '1440'
                                                                   ORDER BY DDATE_STR)
                                                           WHERE ROWNUM = 1)
             AND TO_CHAR(SYSDATE,'YYYY/MM/DD') = (SELECT DDATE_STR
                                                    FROM (SELECT *
                                                            FROM AR_CALENDER
                                                           WHERE CPNY_ID = 'HTSV'
                                                             AND DDATE_STR >= TO_CHAR(SYSDATE, 'YYYY/MM/DD')
                                                             AND TYPEID = '1440'
                                                           ORDER BY DDATE_STR)
                                                   WHERE ROWNUM = 1)
             UNION ALL */
          SELECT EM.SEQ,
                 EM.APPLY_NO,
                 EM.APPLY_TYPE,
                 EM.APPLY_FLAG,
                 EM.AFFIRM_TYPE,
                 EM.AFFIRM_LEVEL,
                 TO_CHAR(OT.APPLY_TIME,'YYYY-MM-DD') APPLY_TIME
            FROM SY_AFFIRM_EMAIL EM,ESS_APPLY_OT OT
           WHERE EM.APPLY_NO = OT.APPLY_NO
             AND 1 = 0 --2021/06/07 HTSV Không tự động từ chối tăng ca nếu ko duyệt
             AND EM.ACTIVITY = 0
             AND EM.APPLY_AFFIRM_FLAG NOT IN ('14014310','14014309','14014308')
             AND TO_CHAR(OT.APPLY_TIME,'YYYY/MM/DD') >= (SELECT DDATE_STR
                                                           FROM (SELECT *
                                                                   FROM AR_CALENDER
                                                                  WHERE CPNY_ID = 'HTSV'
                                                                    AND DDATE_STR < TO_CHAR(SYSDATE, 'YYYY/MM/DD')
                                                                    AND TYPEID = '1440'
                                                                  ORDER BY DDATE_STR DESC)
                                                          WHERE ROWNUM = 1)
             AND TO_CHAR(OT.APPLY_TIME,'YYYY/MM/DD') < (SELECT DDATE_STR
                                                          FROM (SELECT *
                                                                  FROM AR_CALENDER
                                                                 WHERE CPNY_ID = 'HTSV'
                                                                   AND DDATE_STR >= TO_CHAR(SYSDATE, 'YYYY/MM/DD')
                                                                   AND TYPEID = '1440'
                                                                 ORDER BY DDATE_STR)
                                                         WHERE ROWNUM = 1)
             AND TO_CHAR(SYSDATE,'YYYY/MM/DD') = (SELECT DDATE_STR
                                                    FROM (SELECT *
                                                            FROM AR_CALENDER
                                                           WHERE CPNY_ID = 'HTSV'
                                                             AND DDATE_STR >= TO_CHAR(SYSDATE, 'YYYY/MM/DD')
                                                             AND TYPEID = '1440'
                                                           ORDER BY DDATE_STR)
                                                   WHERE ROWNUM = 1);
       --AND NOT EXISTS (SELECT 1 FROM ESS_LEAVE_APPLY_TB TB WHERE TB.APPLY_NO = EM.APPLY_NO AND TB.BATCH_YN = 2) 
       --AND NOT EXISTS (SELECT 1 FROM ESS_APPLY_OT OT WHERE OT.APPLY_NO = EM.APPLY_NO AND OT.BATCH_YN = 2);
    
  BEGIN
    FOR AFFIRM_EMAIL_ROW IN CUR_AFFIRM_EMAIL LOOP
      
        PKG_AFFIRM_EMAIL.PR_AFFIRM_EXECUTE(AFFIRM_EMAIL_ROW.APPLY_NO,
                                           AFFIRM_EMAIL_ROW.APPLY_TYPE,
                                           AFFIRM_EMAIL_ROW.APPLY_FLAG,
                                           '2',
                                           'More than 15 o '||''''||'clock auto veto.',
                                           'AUTO',
                                           '127.0.0.1',
                                           AFFIRM_EMAIL_ROW.AFFIRM_LEVEL,
                                           V_RET);
        
    END LOOP;
    
    PR_LOG_INFO('ALL', '15点后申请自动否决', '执行成功', '');
  EXCEPTION
    WHEN OTHERS THEN
      PR_LOG_INFO('ALL',
                  '15点后申请自动否决',
                  '执行失败',
                  SQLCODE || '--ERROR: PKG_JOB_PRO.PR_APPROVAL_VETO -- ' ||
                  SQLERRM);
      ROLLBACK;
  END;

  /************************
  记录JOB日志
  *************************/
  procedure PR_LOG_INFO(V_CPNY_ID  VARCHAR2,
                        V_JOB_NAME VARCHAR2,
                        V_REMARK   VARCHAR2,
                        V_LOG_INFO VARCHAR2) IS
  BEGIN
    INSERT INTO SY_LOG_INFO
      (CPNY_ID, TYPE_NAME, YYYYMMDD, START_TIME, REMARK, ERROR_INFO)
    VALUES
      (V_CPNY_ID,
       V_JOB_NAME,
       TO_CHAR(SYSDATE, 'YYYYMMDD'),
       SYSDATE,
       V_REMARK,
       V_LOG_INFO);
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
  END;

  /************************
    人员日报生成10:10
  *************************/
  PROCEDURE PR_HR_PERSONNEL_DAILY IS
  BEGIN
    HR_PERSONNEL_DAILY('2',TO_CHAR(SYSDATE,'YYYYMMDD'),'TSTO','11111111','zh');
  END;

  /************************
    当前年假生成1:00 每月第一天
  *************************/
  PROCEDURE AR_CREATE_VACATIONEMP IS
  BEGIN
    PKG_VAC_MANAGE.AR_CREATE_VAC_HTSV('','');
    --PKG_VAC_MANAGE.AR_CREATE_VAC_HAE('','');
    --PKG_VAC_MANAGE.AR_CREATE_VAC_SPC_DL('','');
    --PKG_VAC_MANAGE.AR_CREATE_VAC_SPC_SH('','');
    --PKG_VAC_MANAGE.AR_CREATE_VAC_SPC_HZ('','');
    --PKG_VAC_MANAGE.AR_CREATE_VAC_SPC_NJ('','');
  END;
  
  /************************
    移年年假生成2:00 每年第一天
  *************************/
  PROCEDURE AR_CREATE_LAST_VACATIONEMP IS
  BEGIN
    PKG_VAC_MANAGE.AR_CREATE_LAST_YEAR_VAC_HTSV('','');
    --PKG_VAC_MANAGE.AR_CREATE_LAST_YEAR_VAC_HAE('','');
  END;
  
  /************************
  时候处理  5分钟一次
  *************************/
  PROCEDURE AR_CHANGE_SHIFT_JOB IS
    V_RET VARCHAR(200):= 'OK';
  BEGIN
    AR_DETAIL_CHANGESHIFT_PROC('HTSV' ,V_RET);
    AR_DETAIL_CHANGESHIFT_PROC('HAE' ,V_RET);
    --AR_DETAIL_CHANGESHIFT_PROC('SPC_DL' ,V_RET);
    --AR_DETAIL_CHANGESHIFT_PROC('SPC_SH' ,V_RET);
    --AR_DETAIL_CHANGESHIFT_PROC('SPC_NJ' ,V_RET);
    --AR_DETAIL_CHANGESHIFT_PROC('SPC_HZ' ,V_RET);
  END;
  
  /*******************************
    人员日信息生成  一天一次 1点
  *******************************/
  PROCEDURE PR_HR_PERSONNAL_DAILY IS
  BEGIN
    --添加人员日状态信息  一年
    INSERT INTO HR_EMP_HISTORY_STATUS
      (EMPID,
       PERSON_ID,
       CPNY_ID,
       DATE_STR,
       AR_MONTH,
       EMP_TYPE_CODE,
       --DUTY_NO,
       DEPTNO,
       --STATUS_CODE,
       --POSITION,
       LOCAL_NAME,
       POSITION_NO,
       POST_GRADE_NO,
       POST_FAMILY_NO,
       SHIFT_GROUP,
       PAY_STEP_NO)
      SELECT HR.EMPID,
             HR.PERSON_ID,
             HR.CPNY_ID,
             AR.DDATE_STR,
             TO_CHAR(AR.DDATE, 'YYYYMM'),
             HR.EMP_TYPE_CODE,
             --HR.DUTY_NO,
             HR.DEPTNO,
             --HR.STATUS_CODE,
             --HR.POSITION,
             HR.LOCAL_NAME,
             HR.POSITION_NO,
             HR.POST_GRADE_NO,
             HR.POST_FAMILY,
             HR.SHIFT_NO,
             HR.PAY_STEP_NO
        FROM HR_EMPLOYEE HR, AR_CALENDER AR
       WHERE HR.CPNY_ID = AR.CPNY_ID
         AND AR.DDATE_STR BETWEEN TO_CHAR(HR.DATE_STARTED, 'YYYY/MM/DD') AND
             TO_CHAR(ADD_MONTHS(SYSDATE, 12), 'YYYY/MM/DD')
         AND NOT EXISTS (SELECT 1
                                FROM HR_EMP_HISTORY_STATUS STA
                               WHERE STA.PERSON_ID = HR.PERSON_ID
                                 AND STA.DATE_STR = AR.DDATE_STR)
         AND HR.EMP_OFFICE <> 15120;
    --更新北京、天津考勤机同步信息
    /*UPDATE INF_ZKNET_PSN INF
       SET (LOCAL_NAME,
            DEPTNO,
            UPDATE_DATE,
            TRANSFER_TYPE,
            TRANSFER_FLAG) =
           (SELECT HR.LOCAL_NAME,
                   HR.SHOP_DEPT_NO,
                   SYSDATE,
                   '2',
                   '0'
              FROM HR_EMP_HISTORY_STATUS HR
             WHERE HR.PERSON_ID = INF.PERSON_ID
               AND HR.DATE_STR = TO_CHAR(SYSDATE,'YYYY/MM/DD'))
     WHERE PERSON_ID IN (
           SELECT PERSON_ID 
             FROM HR_EMP_HISTORY_STATUS HRE
            WHERE HRE.CPNY_ID IN ('HTSV','HAE')
              AND HRE.DATE_STR = TO_CHAR(SYSDATE,'YYYY/MM/DD')
              AND HRE.SHOP_DEPT_NO <> INF.DEPTNO
              AND HRE.SHOP_DEPT_NO IS NOT NULL
     );
 --更新上海、南京、杭州考勤机同步信息
    UPDATE INF_ZKNET_PSN_SH INF
       SET (LOCAL_NAME,
            DEPTNO,
            UPDATE_DATE,
            TRANSFER_TYPE,
            TRANSFER_FLAG) =
           (SELECT HR.LOCAL_NAME,
                   GET_ATT_AREA(HR.SHOP_DEPT_NO),
                   SYSDATE,
                   '2',
                   '0'
              FROM HR_EMP_HISTORY_STATUS HR
             WHERE HR.PERSON_ID = INF.PERSON_ID
               AND HR.DATE_STR = TO_CHAR(SYSDATE,'YYYY/MM/DD'))
     WHERE PERSON_ID IN (
           SELECT PERSON_ID 
             FROM HR_EMP_HISTORY_STATUS HRE
            WHERE HRE.CPNY_ID IN ('SPC_SH','SPC_NJ','SPC_HZ')
              AND HRE.DATE_STR = TO_CHAR(SYSDATE,'YYYY/MM/DD')
              AND HRE.SHOP_DEPT_NO <> INF.DEPTNO
              AND HRE.SHOP_DEPT_NO IS NOT NULL
     );*/
     
     
     --删除已处理过的数据
     DELETE FROM AR_SHIFT_CHANGE WHERE END_DATE_STR < TO_CHAR(SYSDATE-20,'YYYY/MM/DD') AND ACTIVITY = 1;
  END;
  
  /*******************************
    班组变更变更日生效  一天一次 0点
  *******************************/
  PROCEDURE PR_AR_SHIFTGROUP_CHANGE IS
    CURSOR CUR_SHIFTGROUP_CHANGE IS
              SELECT PERSON_ID,
                     SHIFT_NO,
                     TO_CHAR(START_DATE, 'YYYY/MM/DD') START_DATE,
                     CREATED_BY,
                     CREATED_IP
                FROM AR_SHIFTGROUP_MANAGEMENT
               WHERE ACTIVITY = 1
                 AND TO_CHAR(START_DATE, 'YYYY/MM/DD') = TO_CHAR(SYSDATE, 'YYYY/MM/DD')
                 AND (PERSON_ID, CREATE_DATE) IN
                     (SELECT PERSON_ID, MAX(CREATE_DATE)
                        FROM AR_SHIFTGROUP_MANAGEMENT
                       WHERE TO_CHAR(START_DATE, 'YYYY/MM/DD') >= TO_CHAR(SYSDATE, 'YYYY/MM/DD')
                         AND ACTIVITY = 1
                       GROUP BY PERSON_ID);
  BEGIN
    
    FOR SHIFTGROUP_CHANGE_ROW IN CUR_SHIFTGROUP_CHANGE LOOP
      
        --更新员工信息表
      UPDATE HR_EMPLOYEE SET
            SHIFT_NO = SHIFTGROUP_CHANGE_ROW.SHIFT_NO
          WHERE PERSON_ID = SHIFTGROUP_CHANGE_ROW.PERSON_ID;
      
      --更新员工历史信息表    
      UPDATE HR_EMP_HISTORY_STATUS
               SET SHIFT_GROUP = SHIFTGROUP_CHANGE_ROW.SHIFT_NO
             WHERE PERSON_ID = SHIFTGROUP_CHANGE_ROW.PERSON_ID
               AND DATE_STR >= SHIFTGROUP_CHANGE_ROW.START_DATE;
               
    END LOOP;
     COMMIT;
     PR_LOG_INFO('ALL', '每天更新当日需变更的员工班组', '执行成功', '');
    EXCEPTION
      WHEN OTHERS THEN
        PR_LOG_INFO('ALL',
                    '每天更新当日需变更的员工班组',
                    '执行失败',
                    SQLCODE || '--ERROR: PKG_JOB_PRO.PR_AR_SHIFTGROUP_CHANGE -- ' ||
                    SQLERRM);
        ROLLBACK;
    
  END;
  
  /************************
  Clear employee card info (10:57, 22:57)
  *************************/
  PROCEDURE CLEAR_AR_MAC_RECORD IS
  BEGIN
    delete from ar_mac_records_htsv ar where to_char(ar.r_time,'YYYY/MM/DD') = TO_CHAR(SYSDATE,'YYYY/MM/DD') and ar.insert_by = 'M';
    COMMIT;
    PR_LOG_INFO('ALL', 'Clear employee card info', 'successfull', '');
    
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      PR_LOG_INFO('ALL',
                  'Clear employee card info',
                  'fail',
                  SQLCODE || '--ERROR: PKG_JOB_PRO.CLEAR_AR_MAC_RECORD -- ' ||
                  SQLERRM);
      ROLLBACK;
  END;
  
  /************************************
    ERP 人员部门参考信息生成  一天一次 
  *************************************/
  PROCEDURE PR_ERP_EMP_INTERFACE IS
  BEGIN
    PKG_INF_PRO.PR_SYNC_CODEINFO_MDG_INFO;
    PKG_INF_PRO.PR_SYNC_DEPTINFO_MDG_INFO;
    PKG_INF_PRO.PR_SYNC_EMPINFO_MDG_INFO;
  END;
END PKG_JOB_PRO;
/

