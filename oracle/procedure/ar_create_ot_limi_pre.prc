CREATE OR REPLACE PROCEDURE "AR_CREATE_OT_LIMI_PRE" ( IN_AR_MONTH_STR VARCHAR2 )  IS

VAR_AR_MONTH_STR VARCHAR2(100) := TO_CHAR(ADD_MONTHS(TO_DATE(IN_AR_MONTH_STR,'YYYYMM'),1),'YYYYMM');
VAR_COUNT  NUMBER;
  /******************************************************************************
     NAME:       AR_CHANGE_LEAVE_DAYS_P
     PURPOSE:    定时插入加班上限
     ---------  ----------  ---------------  ------------------------------------
     1.0        27/11/2015   ESPRINCE       1. CREATED THIS PROCEDURE.

  ******************************************************************************/
BEGIN
    --判断当月是否生成加班上限数据
    SELECT COUNT(*) INTO VAR_COUNT FROM ESS_OVERTIME_LIMIT_APPLY A WHERE A.AR_MONTH_STR=VAR_AR_MONTH_STR;
    IF VAR_COUNT = 0 THEN 
    
    INSERT  INTO ESS_OVERTIME_LIMIT_APPLY
        (OT_LIMIT_NO,
         PERSON_ID,
         AR_MONTH_STR,
         DEPTNO,
         POST_GRADE_NO,
         REMOVE_YN,
         DEFAULT_TIME,
         FINAL_ADJUST_TIME,
         LOCK_YN,
         AFFIRM_FLAG,
         ACTIVITY,
         CREATE_DATE,
         CREATED_BY,
         DIV_GP
        )
    SELECT  ESS_OVERTIME_LIMIT_APPLY_SEQ.NEXTVAL,
            HR.PERSON_ID,
            VAR_AR_MONTH_STR,
            HR.DEPTNO,
            HR.POST_GRADE_NO,
            CASE WHEN HR.PERSON_ID IN (
                SELECT AA.PERSON_ID  FROM ESS_OVERTIME_LIMIT_APPLY AA WHERE AA.AR_MONTH_STR=IN_AR_MONTH_STR AND AA.REMOVE_YN=0
              ) THEN 0  ELSE 1 END,
            CASE
             WHEN SUBSTR(SC.DESCRIPTION, 0, 1) = 'P' THEN 36
             WHEN SUBSTR(SC.DESCRIPTION, 0, 1) = 'G' THEN 22
             ELSE 0
            END,
            CASE
             WHEN SUBSTR(SC.DESCRIPTION, 0, 1) = 'P' THEN 36
             WHEN SUBSTR(SC.DESCRIPTION, 0, 1) = 'G' THEN 22
             ELSE 0
            END,
            'N',
            14014306,
            0,
            SYSDATE,
            'SYS',
            CASE
             WHEN SUBSTR(SC.DESCRIPTION, 0, 1) = 'P' THEN 'P'
             WHEN SUBSTR(SC.DESCRIPTION, 0, 1) = 'G' THEN 'G'
             ELSE ''
            END
        from   HR_EMPLOYEE HR,SY_CODE SC
        where HR.POST_GRADE_NO = SC.CODE_NO(+)
        AND   hr.cpny_id='TSTO'
        AND  (HR.DATE_LEFT IS NULL OR
               HR.DATE_LEFT >=
               TO_DATE(TO_CHAR(SYSDATE,'YYYY/MM/DD'), 'YYYY/MM/DD'))
        AND HR.EMPID NOT LIKE '11111%'
        AND HR.POST_GRADE_NO <> '400097';
     END IF;
END;
/

