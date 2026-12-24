CREATE OR REPLACE PACKAGE BODY "PKG_ESS_OT_EXCEL_IMP" IS
/******************************************************************************
     NAME:       PKG_ESS_LEAVE_EXCEL_IMP
     PURPOSE:    加班信息处理

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2014-9-4    wangqiang       1. Created this package body.
  /******************************************************************************/
procedure PR_VALID_ESS_OT_DATA(V_PERSON_ID IN VARCHAR2,
                                    V_CPNY_ID   IN VARCHAR2,
                                    V_RET       IN OUT VARCHAR2) is
    V_ERR_CODE VARCHAR2(10);
    V_ERR_CNT  NUMERIC(10);
  BEGIN
    V_ERR_CODE := 'OK';
    --初始化错误提示
    DELETE FROM ESS_OT_APPLY_TB_EXCEL_TEMP WHERE EMPID IS NULL;
    UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = '', A.RESULT_FLAG = 'N'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID;
       
    UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A SET A.OT_FROM_TIME =  '0'||A.OT_FROM_TIME WHERE  length(A.OT_FROM_TIME) = 4;
    UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A SET A.OT_TO_TIME =  '0'||A.OT_TO_TIME WHERE  length(A.OT_TO_TIME) = 4;
    --去除数据中的空格
    UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A
       SET A.EMPID           = trim(A.EMPID),
           A.APPLY_NAME      = trim(A.APPLY_NAME),
           A.APPLY_OT_REMARK    = trim(A.APPLY_OT_REMARK),
           A.OT_TYPE_CODE = trim(A.OT_TYPE_CODE)
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID;
    --上传数据重复数据检查
    UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP  A
       SET A.UPLOAD_ERROR_MSG = A.UPLOAD_ERROR_MSG || '[Upload data duplication]', --上传数据重复
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND (EMPID,APPLY_OT_DATE, OT_FROM_TIME, OT_TO_TIME) IN
           (SELECT B.EMPID,
                   B.APPLY_OT_DATE,
                   B.OT_FROM_TIME,
                   B.OT_TO_TIME
              FROM ESS_OT_APPLY_TB_EXCEL_TEMP B
             WHERE B.CPNY_ID = V_CPNY_ID
               AND B.UPLOAD_BY = V_PERSON_ID
             GROUP BY B.EMPID,
                      B.APPLY_OT_DATE,
                      B.OT_FROM_TIME,
                      B.OT_TO_TIME
            HAVING COUNT(1) > 1);
  
    --1:员工号验证
    UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[Have not employee no]', --社号不存在
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND NOT EXISTS (SELECT 1
              FROM HR_EMPLOYEE HR
             WHERE HR.EMPID = A.EMPID
               AND HR.CPNY_ID = V_CPNY_ID AND HR.EMP_OFFICE <> '15120');
      
     --权限不足
      UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A
      SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') ||
                               '[Employee no is not within your manage]', --此社号不在你的管辖范围内
          A.RESULT_FLAG      = 'E'
    WHERE A.CPNY_ID = V_CPNY_ID
      AND A.UPLOAD_BY = V_PERSON_ID
      AND GET_DEPT_NO(GET_PERSON_ID(A.EMPID)) NOT IN  (SELECT C.DEPTNO FROM HR_DEPARTMENT D,
               (SELECT DEPTNO FROM AR_SUPERVISOR_INFO WHERE PERSON_ID = V_PERSON_ID) C
         WHERE (D.DATE_CREATED < SYSDATE AND D.DATE_ENDED > SYSDATE OR
               D.DATE_ENDED IS NULL)
           AND D.CPNY_ID = V_CPNY_ID
           AND D.DEPTNO = C.DEPTNO(+)
           AND C.DEPTNO IS NOT NULL
           AND D.USE_YN = 'Y'
         START WITH D.PARENT_DEPT_NO = '0'
                AND D.CPNY_ID = V_CPNY_ID
        CONNECT BY PRIOR D.DEPTNO = D.PARENT_DEPT_NO);
    --考勤申请锁定验证
    UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[This date is locked for overtime apply.]', --该日期加班申请已锁定
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND A.UPLOAD_BY NOT IN ('35448253','35451298')
       AND 1 = (SELECT LOCK_OT_FLAG 
                  FROM AR_DEPARTMENT_MANAGE AR
                 WHERE AR.DEPT_NO = (SELECT DEPTNO 
                                       FROM HR_EMPLOYEE E 
                                      WHERE E.EMPID = A.EMPID) 
                   AND AR.LOCK_DATE = replace(replace(A.APPLY_OT_DATE,'.','-'),'/','-'));
    --加班时长验证
        UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[Overtime hours are less than 0]', --加班时长小于
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND A.OFFSET_YN = 0
       --AND TO_DATE(A.OT_FROM_TIME,'HH24:MI') >= TO_DATE(A.OT_TO_TIME,'HH24:MI');
       AND get_ot_length_spc(get_emp_personid(A.EMPID, A.CPNY_ID),A.CPNY_ID,A.APPLY_OT_DATE,
							get_ot_type_code(get_emp_personid(A.EMPID, A.CPNY_ID),A.CPNY_ID,A.APPLY_OT_DATE,A.ADJUST_YN,A.SPECIAL_YN)
							,CASE WHEN length(A.OT_FROM_TIME) = 4 THEN '0'||A.OT_FROM_TIME ELSE A.OT_FROM_TIME END
							,CASE WHEN length(A.OT_TO_TIME) = 4 THEN '0'||A.OT_TO_TIME ELSE A.OT_TO_TIME END,A.DEDUCT_YN)  <= 0;
    
    --This month not more than 25 hours
    UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[Limit Over time (This month not more than 40 hours)]', --????
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND 1 = (SELECT HR.OT_LIMIT FROM HR_EMPLOYEE HR WHERE HR.EMPID = A.EMPID
                AND (GET_AR_OT_TOTAIL(replace(replace(A.APPLY_OT_DATE,'.','/'),'-','/'),V_CPNY_ID,HR.PERSON_ID,'30') + 
                (SELECT SUM((TO_DATE(A.OT_TO_TIME, 'HH24:MI') - TO_DATE(A.OT_FROM_TIME, 'HH24:MI')) * 24)
                   FROM ESS_OT_APPLY_TB_EXCEL_TEMP WHERE EMPID = A.EMPID AND UPLOAD_BY = V_PERSON_ID) >= 40));
                   
    --This month not more than 40 hours
    UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[Limit Over time (This Year not more than 300 hours)]', --????
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND 1 = (SELECT HR.OT_LIMIT_100 FROM HR_EMPLOYEE HR WHERE HR.EMPID = A.EMPID
                AND (GET_AR_OT_TOTAIL(replace(replace(A.APPLY_OT_DATE,'.','/'),'-','/'),V_CPNY_ID,HR.PERSON_ID,'200') + 
                (SELECT SUM((TO_DATE(A.OT_TO_TIME, 'HH24:MI') - TO_DATE(A.OT_FROM_TIME, 'HH24:MI')) * 24)
                   FROM ESS_OT_APPLY_TB_EXCEL_TEMP WHERE EMPID = A.EMPID AND UPLOAD_BY = V_PERSON_ID) >  300)) ; 
    
    --Pregnant or nursing baby
    UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[Limit Over time (Pregnant or nursing baby)]', --????
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID  --Pregnancy 2022/08/31 before:60 - after: 100
       AND 0 = (SELECT MIN(HR.OT_FLAG) FROM hr_special_matter HR WHERE HR.PERSON_ID = get_person_id(A.EMPID) AND HR.ACTIVITY = '1'
                  AND ((replace(replace(A.APPLY_OT_DATE,'.','/'),'-','/') BETWEEN TO_CHAR(HR.END_DATE - 100, 'YYYY/MM/DD') AND TO_CHAR(HR.END_DATE, 'YYYY/MM/DD' )
                             AND HR.INFOR_DIS_CODE = '14014362')
                       OR (replace(replace(A.APPLY_OT_DATE,'.','/'),'-','/') BETWEEN TO_CHAR(HR.START_DATE, 'YYYY/MM/DD') AND TO_CHAR(HR.END_DATE, 'YYYY/MM/DD' )
                             AND HR.INFOR_DIS_CODE = '14014364')))
              ;
                   
    --???????
    UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A
        SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[Over time exist]', --????
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND AR_GET_OT_CLASH('123456',get_person_id(A.EMPID),A.apply_ot_date ||' '|| A.OT_FROM_TIME ,A.apply_ot_date ||' '||A.OT_TO_TIME,'0') > 0;
       --???????
    UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A
        SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[Over time exist]', --????
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND (get_person_id(A.EMPID),APPLY_OT_DATE, OT_FROM_TIME) IN
           (SELECT B.Person_Id,
                   to_char(b.apply_ot_date,'YYYY/MM/DD'),
                   to_char(b.ot_from_time,'HH24:MI')
              FROM ESS_APPLY_OT B
             WHERE B.CPNY_ID = V_CPNY_ID
              AND B.PERSON_ID = get_person_id(A.EMPID)
              AND B.AFFIRM_FLAG NOT IN ('14014309','14014310')
             GROUP BY B.Person_Id,
                      B.APPLY_OT_DATE,
                      B.OT_FROM_TIME
            HAVING COUNT(1) > 1);
    
    UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A
        SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[Reason can not null]', 
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND (A.APPLY_OT_REMARK IS NULL OR A.APPLY_OT_REMARK = ' ');
       
    --加班开始日期验证
    UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[The start date of overtime is not legal.]', --加班开始日期不合法
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND ISDATE(APPLY_OT_DATE || ' ' || OT_FROM_TIME) = 0;
  
    --加班结束日期验证
    UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[The end date of overtime is not legal.]', --加班结束日期不合法
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND ISDATE(APPLY_OT_DATE || ' ' || OT_TO_TIME) = 0;
       
       --加班日期验证
    UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[The apply date of overtime is not valid, apply date can not future unless rest day.]', --加班结束日期不合法
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND replace(replace(A.APPLY_OT_DATE,'.','/'),'-','/') > TO_CHAR(SYSDATE + 3, 'YYYY/MM/DD') 
       AND GET_AR_DATETYPE(GET_EMP_PERSONID(A.EMPID,V_CPNY_ID),A.APPLY_OT_DATE,V_CPNY_ID) = '1440';
       
    --加班日期验证
    UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[The apply date of overtime is not valid, apply date can not future unless rest day.]', --加班结束日期不合法
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND replace(replace(A.APPLY_OT_DATE,'.','/'),'-','/') > TO_CHAR(SYSDATE + 5, 'YYYY/MM/DD') 
       AND GET_AR_DATETYPE(GET_EMP_PERSONID(A.EMPID,V_CPNY_ID),A.APPLY_OT_DATE,V_CPNY_ID) <> '1440';
    
     --与现有加班冲突
     UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A
   SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[Conflict with existing overtime.]', --与现有加班冲突
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND  EXISTS (SELECT 1
                        FROM ESS_APPLY_OT B,
                        HR_EMPLOYEE HR
                       WHERE B.PERSON_ID = HR.PERSON_ID
                       AND HR.EMPID = A.EMPID
                       AND HR.CPNY_ID = V_CPNY_ID
                       AND B.ACTIVITY = 1
                       AND B.AFFIRM_FLAG NOT IN ('14014309','14014310')
                       AND ((COMPOSE_DATE(A.APPLY_OT_DATE,A.OT_FROM_TIME) >= COMPOSE_DATE_DATE(B.APPLY_OT_DATE,TO_CHAR(B.OT_FROM_TIME,'HH24:MI'))
                           	AND COMPOSE_DATE(A.APPLY_OT_DATE,A.OT_FROM_TIME) < COMPOSE_DATE_DATE(B.APPLY_OT_DATE,TO_CHAR(B.OT_TO_TIME,'HH24:MI')))
                            OR (COMPOSE_DATE(A.APPLY_OT_DATE,A.OT_TO_TIME) > COMPOSE_DATE_DATE(B.APPLY_OT_DATE,TO_CHAR(B.OT_FROM_TIME,'HH24:MI'))
                           	AND COMPOSE_DATE(A.APPLY_OT_DATE,A.OT_TO_TIME) <= COMPOSE_DATE_DATE(B.APPLY_OT_DATE,TO_CHAR(B.OT_TO_TIME,'HH24:MI')))
                            OR (COMPOSE_DATE(A.APPLY_OT_DATE,A.OT_FROM_TIME) < COMPOSE_DATE_DATE(B.APPLY_OT_DATE,TO_CHAR(B.OT_FROM_TIME,'HH24:MI'))
                           	AND COMPOSE_DATE(A.APPLY_OT_DATE,A.OT_TO_TIME) > COMPOSE_DATE_DATE(B.APPLY_OT_DATE,TO_CHAR(B.OT_TO_TIME,'HH24:MI'))))
                      );

   --没有审批者
   UPDATE ESS_OT_APPLY_TB_EXCEL_TEMP A
          SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') ||'[No have approver.]',
              A.RESULT_FLAG      = 'E'
        WHERE A.CPNY_ID = V_CPNY_ID 
          AND A.UPLOAD_BY = V_PERSON_ID 
          AND 0 = (SELECT AFFIRM_COUNT FROM (SELECT B.LINE_ID,GET_COUNT_BY_SQL(PKG_AFFIRM_EMAIL.GET_AFFIRMOR_LIST('31',
                                                                           GET_PERSON_ID(B.EMPID),
                                                                           (SELECT OT_TYPE_CODE 
                                                                              FROM ESS_APPLY_OT_PARAM OT_PARAM 
                                                                             WHERE OT_PARAM.ADJUST_YN = NVL(B.ADJUST_YN,0) 
                                                                               AND OT_PARAM.SPECIAL_YN = NVL(B.SPECIAL_YN,0) 
                                                                               AND OT_PARAM.CPNY_ID = V_CPNY_ID
                                                                               AND OT_PARAM.TYPE_ID = get_ar_datetype(GET_PERSON_ID(B.EMPID),
                                                                                                                      B.APPLY_OT_DATE,
                                                                                                                      V_CPNY_ID)),
                                                                           GET_OT_LENGTH_SPC(GET_PERSON_ID(B.EMPID),
                                                                                             V_CPNY_ID,
                                                                                             B.APPLY_OT_DATE,
                                                                                             (SELECT OT_TYPE_CODE 
                                                                                                FROM ESS_APPLY_OT_PARAM OT_PARAM 
                                                                                               WHERE OT_PARAM.ADJUST_YN = NVL(B.ADJUST_YN,0) 
                                                                                                 AND OT_PARAM.SPECIAL_YN = NVL(B.SPECIAL_YN,0) 
                                                                                                 AND OT_PARAM.CPNY_ID = V_CPNY_ID
                                                                                                 AND OT_PARAM.TYPE_ID = get_ar_datetype(GET_PERSON_ID(B.EMPID),
                                                                                                                                        B.APPLY_OT_DATE,
                                                                                                                                        V_CPNY_ID)),
                                                                                             TO_CHAR(TO_DATE(B.OT_FROM_TIME,'HH24:MI'),'HH24:MI'),
                                                                                             TO_CHAR(TO_DATE(B.OT_TO_TIME,'HH24:MI'),'HH24:MI'),
                                                                                             B.DEDUCT_YN),
                                                                           'zh')) AFFIRM_COUNT FROM ESS_OT_APPLY_TB_EXCEL_TEMP B 
                                                                                WHERE B.CPNY_ID = V_CPNY_ID 
                                                                                  AND B.UPLOAD_BY = V_PERSON_ID
                                                                                  ) C WHERE C.LINE_ID = A.LINE_ID);
       
    v_ret := V_ERR_CODE;
  EXCEPTION
    WHEN OTHERS THEN
      v_ret := SQLCODE ||
               '--ERROR: PKG_ESS_OT_EXCEL_IMP.PR_VALID_ESS_OT_DATA -- ' ||
               SQLERRM;
  end PR_VALID_ESS_OT_DATA;

/******************************************************
Desc: 加班信息处理
*******************************************************/
procedure  PR_IMPORT_ESS_OT_DATA(
                  V_PERSON_ID IN VARCHAR2 ,
                  V_CPNY_ID IN VARCHAR2 ,
                  V_RET IN OUT VARCHAR2)
is
V_VALID_FLAG VARCHAR2(10);
V_ERR_CODE   VARCHAR2(10);
V_APPLY_NO   VARCHAR2(20);
V_BATCH_APPLY_NO VARCHAR2(20);
V_PERSONID   VARCHAR2(10);
V_APPLY_TYPE   VARCHAR2(10);
V_OT_FROM_TIME   DATE;
V_OT_TO_TIME   DATE;
V_OT_APPLY_HOUR  NUMBER :=0;
V_COUNT   NUMBER:=0;
V_INDEX   NUMBER:=0;
V_SQL   VARCHAR2(5000);
V_AFFIRM_STR VARCHAR2(8000);
  --定义导入数据游标
CURSOR OT_APPLY_TB_EXCEL IS

       SELECT  HR.PERSON_ID,
               HR.LOCAL_NAME,
               HR.POST_GRADE_NO,
               GET_GLOBAL_NAME(HR.POST_GRADE_NO,'vi') POST_GRADE_NAME,
               OT.APPLY_NO,
               TO_CHAR(OT.APPLY_OT_DATE,'DD/MM/YYYY') APPLY_OT_DATE,
               '31' OT_TYPE_NO,
               (SELECT OT_TYPE_CODE 
                  FROM ESS_APPLY_OT_PARAM A WHERE A.ADJUST_YN = NVL(OT.ADJUST_YN,0) 
                   AND A.SPECIAL_YN = NVL(OT.SPECIAL_YN,0) AND A.CPNY_ID = V_CPNY_ID
                   AND A.TYPE_ID = get_ar_datetype(HR.PERSON_ID,TO_CHAR(OT.APPLY_OT_DATE,'YYYY/MM/DD'),V_CPNY_ID)) OT_TYPE_CODE,
               GET_OT_LENGTH_SPC(HR.PERSON_ID,
                                 V_CPNY_ID,
                                 TO_CHAR(OT.APPLY_OT_DATE,'YYYY.MM.DD'),
                                 (SELECT OT_TYPE_CODE 
                                    FROM ESS_APPLY_OT_PARAM A 
                                   WHERE A.ADJUST_YN = NVL(OT.ADJUST_YN,0) 
                                     AND A.SPECIAL_YN = NVL(OT.SPECIAL_YN,0)
                                     AND A.CPNY_ID = V_CPNY_ID
                                     AND A.TYPE_ID = get_ar_datetype(HR.PERSON_ID,TO_CHAR(OT.APPLY_OT_DATE,'YYYY/MM/DD'),V_CPNY_ID)),
                                 TO_CHAR(OT.OT_FROM_TIME,'HH24:MI'),
                                 TO_CHAR(OT.OT_TO_TIME,'HH24:MI'),
                                 NVL(OT.DEDUCT_YN,0)) OT_HOURS,
               NVL(OT.DEDUCT_YN,0) DEDUCT_YN,
               V_CPNY_ID,
               TO_CHAR(OT.CREATE_DATE,'DD/MM/YYYY') CREATE_DATE,
               OT.CREATED_BY
           FROM HR_EMPLOYEE HR,ESS_APPLY_OT OT
          WHERE HR.PERSON_ID = OT.PERSON_ID
            AND OT.CPNY_ID = V_CPNY_ID
            AND OT.CPNY_ID = HR.CPNY_ID
            AND OT.CREATED_BY = V_PERSON_ID
            AND OT.CREATE_DATE = TO_DATE('1990-01-14','YYYY-MM-DD');            

BEGIN
    V_ERR_CODE:='';
    
    --PR_VALID_ESS_OT_DATA(V_PERSON_ID, V_CPNY_ID, V_RET);
    V_VALID_FLAG := V_RET;

    --V_VALID_FLAG :='OK';
    IF V_VALID_FLAG != 'OK' THEN
       V_ERR_CODE := 'NG';
    ELSE


 /*            INSERT INTO ess_apply_ot_batch a

               (--APPLY_NO,
                PERSON_ID,
                APPLY_OT_TYPE_CODE,
                APPLY_OT_DATE,
                APPLY_OT_REMARK,
                BEGIN_DAY_OFFSET,
                OT_DEDUCT_TIME,
                END_DAY_OFFSET,
                OT_FROM_TIME,
                OT_TO_TIME,
                CURRENT_AFFIRM_ID,
                OT_TYPE_NO,
                OT_TYPE_CODE,
                OT_APPLY_HOUR,
                OT_APPLY_MINUTE,
                AFFIRM_FLAG,
                ADJUST_YN,
                OT_TIME_TYPE,
                APPLY_TYPE,
                OT_PLACE_TYPE,
                CREATE_DATE,
                CREATED_BY,
                UPDATE_DATE,
                UPDATED_BY,
                ACTIVITY,
                ORDERNO,
                BATCH_APPLY_NO,
                IF_ZS)
               (SELECT

               --  T.APPLY_NO,
                 T.PERSON_ID,
                 T.APPLY_OT_TYPE_CODE,
                 T.APPLY_OT_DATE,
                 T.APPLY_OT_REMARK,
                 T.BEGIN_DAY_OFFSET,
                 T.OT_DEDUCT_TIME,
                 T.END_DAY_OFFSET,
                 T.OT_FROM_TIME,
                 T.OT_TO_TIME,
                 T.CURRENT_AFFIRM_ID,
                 T.OT_TYPE_NO,
                 T.OT_TYPE_CODE,
                -- T.OT_APPLY_HOUR,
                 ESS_OT_MAX('A',T.PERSON_ID,T.OT_TYPE_CODE,get_cpnyid_t(T.PERSON_ID),ROUND(NVL(DECODE(T.OT_TIME_TYPE,'L',T.OT_APPLY_HOUR,(ROUND((T.OT_TO_TIME - T.OT_FROM_TIME) * 24, 2) -

                   NVL(get_shengchan_ot_deduct(T.OT_FROM_TIME,
                                        T.OT_TO_TIME,
                         get_last_shiftno_ot(HR.CPNY_ID,
                                       HR.PERSON_ID,
                                       TO_CHAR(T.OT_FROM_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                                      TO_CHAR( T.OT_TO_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                                       NVL(T.OT_TYPE_CODE,'0'),
                                        NVL(T.END_DAY_OFFSET,'0'),t.ot_type_code,'BATCH'), TO_CHAR(T.OT_FROM_TIME,
                       'YYYY/MM/DD') ),0)/60


                   )),0),2)) OT_LENGTH,
                 T.OT_APPLY_MINUTE,
                 T.AFFIRM_FLAG,
                 T.ADJUST_YN,
                 T.OT_TIME_TYPE,
                 T.APPLY_TYPE,
                 T.OT_PLACE_TYPE,
                 TO_DATE('1990-01-14', 'YYYY-MM-DD'),
                 T.CREATED_BY,
                 T.UPDATE_DATE,
                 T.UPDATED_BY,
                 1,
                 T.ORDERNO,
                 ess_apply_SEQ.Nextval,
                 T.IF_ZS

                  FROM ess_apply_ot_batch_TEMP T, HR_EMPLOYEE HR
                 WHERE T.PERSON_ID = HR.PERSON_ID
                   AND HR.CPNY_ID = V_CPNY_ID
                   AND t.created_by = V_PERSON_ID);
        --导入数据分组，决裁者一样的分配相同的apply_no
        SELECT COUNT(1) INTO V_COUNT FROM ess_apply_ot_batch
               WHERE CREATE_DATE = TO_DATE('1990-01-14','YYYY-MM-DD')
               AND created_by = V_PERSON_ID
               AND APPLY_NO IS NULL;
        --次导入分配一个相同的批次号
        SELECT ess_apply_seq.nextval INTO V_BATCH_APPLY_NO FROM DUAL;
        WHILE V_COUNT > 0 LOOP
          V_INDEX := 0;
          SELECT ess_apply_seq.nextval INTO V_APPLY_NO FROM DUAL;
          FOR OT_APPLY_ROW IN BATCH_OT_APPLY LOOP
            IF V_INDEX = 0 THEN
              UPDATE ess_apply_ot_batch SET APPLY_NO = V_APPLY_NO WHERE BATCH_APPLY_NO = OT_APPLY_ROW.BATCH_APPLY_NO;
              V_PERSONID := OT_APPLY_ROW.PERSON_ID;
              V_APPLY_TYPE := OT_APPLY_ROW.OT_TYPE_CODE;
              V_OT_FROM_TIME := OT_APPLY_ROW.OT_FROM_TIME;
              V_OT_TO_TIME := OT_APPLY_ROW.OT_TO_TIME;
              V_OT_APPLY_HOUR := OT_APPLY_ROW.OT_APPLY_HOUR;
            ELSE

                        IF fn_checkAffirm(V_PERSONID,'31',
                          GET_TYPECODE_FOR_AFFIRMLIST(V_PERSONID,V_CPNY_ID, V_APPLY_TYPE),
                          V_OT_APPLY_HOUR,
                        OT_APPLY_ROW.PERSON_ID,'31',
                        GET_TYPECODE_FOR_AFFIRMLIST( OT_APPLY_ROW.PERSON_ID,V_CPNY_ID, OT_APPLY_ROW.OT_TYPE_CODE),
                          OT_APPLY_ROW.OT_APPLY_HOUR
                          ) = 1 THEN
                           UPDATE ess_apply_ot_batch SET APPLY_NO = V_APPLY_NO WHERE BATCH_APPLY_NO = OT_APPLY_ROW.BATCH_APPLY_NO;
                        END IF;


            END IF;
            V_INDEX := V_INDEX + 1;
          END LOOP;
          --按分组后的apply_no 插入决裁者



           SELECT get_affirmorlist_by_person_id('31',V_PERSONID,
                  GET_TYPECODE_FOR_AFFIRMLIST(V_PERSONID,V_CPNY_ID,V_APPLY_TYPE),V_OT_APPLY_HOUR)
                   INTO V_SQL FROM DUAL;



                  V_SQL :=' INSERT INTO ESS_AFFIRM A (ESS_AFFIRM_NO,  APPLY_NO, AFFIRM_FLAG, AFFIRM_LEVEL, AFFIRMOR_ID, ' ||
                  ' CREATE_DATE, CREATED_BY, ACTIVITY, APPLY_TYPE  ) ' ||
                  ' SELECT ESS_AFFIRM_SEQ.NEXTVAL, :V_APPLY_NO,0,TB.AFFIRM_LEVEL, TB.AFFIRMOR_ID, SYSDATE, :V_PERSON_ID,1,31 ' ||
                  ' FROM ( ' || V_SQL || ' ) TB ';



                  EXECUTE IMMEDIATE V_SQL
                  USING V_APPLY_NO,V_PERSONID;
          --按分好组的休假提取apply_no 插入休假表中

*/
          insert into ess_apply_ot
            (APPLY_NO,
            PERSON_ID,
            APPLY_OT_DATE,
            OT_FROM_TIME,
            OT_TO_TIME,
            APPLY_OT_REMARK,
            OT_TYPE_NO,
            OT_TYPE_CODE,
            OT_APPLY_HOUR,
            AFFIRM_FLAG,
            --ADJUST_YN,
            --SPECIAL_YN,
            OFFSET_YN,
            DEDUCT_YN,
            ACTIVITY,
            APPLY_TIME,
            CPNY_ID,
            BATCH_YN,
            CREATE_DATE,
            CREATED_BY
             )
            (
             SELECT 
                 ESS_APPLY_SEQ.NEXTVAL,
                 HR.PERSON_ID,
                 TO_DATE(OT.APPLY_OT_DATE,'YYYY-MM-DD'),
                 TO_DATE(OT.APPLY_OT_DATE||' '||OT.OT_FROM_TIME,'YYYY-MM-DD HH24:MI'),
                 TO_DATE(OT.APPLY_OT_DATE||' '||OT.OT_TO_TIME,'YYYY-MM-DD HH24:MI'),
                 OT.APPLY_OT_REMARK,
                 '31',
                 (SELECT OT_TYPE_CODE 
                 FROM ESS_APPLY_OT_PARAM A WHERE A.ADJUST_YN = NVL(OT.ADJUST_YN,0) 
                 AND A.SPECIAL_YN = NVL(OT.SPECIAL_YN,0) AND A.CPNY_ID = V_CPNY_ID
                 AND A.TYPE_ID = get_ar_datetype(HR.PERSON_ID,OT.APPLY_OT_DATE,V_CPNY_ID)),
                 GET_OT_LENGTH_SPC(HR.PERSON_ID,V_CPNY_ID,OT.APPLY_OT_DATE,(SELECT OT_TYPE_CODE 
                 FROM ESS_APPLY_OT_PARAM A WHERE A.ADJUST_YN = NVL(OT.ADJUST_YN,0) 
                 AND A.SPECIAL_YN = NVL(OT.SPECIAL_YN,0) AND A.CPNY_ID = V_CPNY_ID
                 AND A.TYPE_ID = get_ar_datetype(HR.PERSON_ID,OT.APPLY_OT_DATE,V_CPNY_ID)),TO_CHAR(TO_DATE(OT.OT_FROM_TIME,'HH24:MI'),'HH24:MI'),TO_CHAR(TO_DATE(OT.OT_TO_TIME,'HH24:MI'),'HH24:MI'),OT.DEDUCT_YN),
                 '14014306',
                 OT.OFFSET_YN,
                 OT.DEDUCT_YN,
                 --OT.ADJUST_YN,
                 --OT.SPECIAL_YN,
                 '1',
                 SYSDATE,
                 V_CPNY_ID,
                 '1',
                 TO_DATE('1990.01.14','YYYY.MM.DD'),
                 OT.UPLOAD_BY
             FROM HR_EMPLOYEE HR,ESS_OT_APPLY_TB_EXCEL_TEMP OT
             WHERE HR.EMPID = OT.EMPID
            AND OT.CPNY_ID = V_CPNY_ID
            AND OT.CPNY_ID = HR.CPNY_ID
            AND OT.UPLOAD_BY = V_PERSON_ID
            AND OT.RESULT_FLAG = 'N'
            );
            
       FOR OT_APPLY_TB_ROW IN OT_APPLY_TB_EXCEL LOOP
          EXIT WHEN OT_APPLY_TB_EXCEL%NOTFOUND;
         BEGIN
           
            --插入当前申请人进审批箱
            INSERT INTO SY_AFFIRM_EMAIL
                        (SEQ,
                         AFFIRM_TYPE,
                         APPLY_NO,
                         APPLY_TYPE,
                         APPLY_PERSON_ID,
                         AFFIRM_PERSON_ID,
                         TITLE,
                         AFFIRM_LEVEL,
                         AFFIRM_FLAG,
                         AFFIRM_URL,
                         ACTIVITY,
                         CREATE_DATE,
                         CREATED_IP,
                         CREATED_BY,
                         UPDATE_DATE,
                         UPDATED_IP,
                         UPDATED_BY,
                         APPLY_TYPE_CODE,
                         APPLY_PERSON_INFO,
                         APPLY_AFFIRM_FLAG,
                         APPLY_FLAG,
                         EMAIL_TITLE,
                         EMAIL_CONTENT,
                         SEND_FLAG,
                         AFFIRM_DATE,
                         READ_FLAG
                         )
                      VALUES
                        (ESS_AFFIRM_SEQ.NEXTVAL,
                         4,
                         OT_APPLY_TB_ROW.APPLY_NO,
                         OT_APPLY_TB_ROW.OT_TYPE_CODE,
                         V_PERSON_ID, --OT_APPLY_TB_ROW.PERSON_ID,
                         V_PERSON_ID, --OT_APPLY_TB_ROW.PERSON_ID,
                         'OverTime Application('||OT_APPLY_TB_ROW.LOCAL_NAME||')[Date:'||OT_APPLY_TB_ROW.APPLY_OT_DATE||']',
                         0,
                         '0',
                         DECODE(OT_APPLY_TB_ROW.OT_TYPE_NO,'31','/ess/infoApply/viewApprovaledOt','21','/ess/infoApply/viewApprovaledLeave','218197','/ess/infoApply/viewAttendanceEx'),
                         DECODE(0,0,3,0),
                         SYSDATE,
                         '',
                         V_PERSON_ID,
                         SYSDATE,
                         '',
                         V_PERSON_ID,
                         OT_APPLY_TB_ROW.OT_TYPE_NO,
                         OT_APPLY_TB_ROW.LOCAL_NAME||'/'||OT_APPLY_TB_ROW.POST_GRADE_NAME,
                         '14014306',
                         '0',
                         '?approval to remind??CHR?' || GET_CODE_NAME(OT_APPLY_TB_ROW.OT_TYPE_CODE,'vi') || 'OverTime Application('||OT_APPLY_TB_ROW.LOCAL_NAME||')[Date:'||OT_APPLY_TB_ROW.APPLY_OT_DATE||']',
                         '',--您有未决裁的审批，请尽快<a href="http://{MAIL_LOGIN_HOST}?reqSysType=Partner&reqCpny=SST&emp_number=[MAIL_LOGIN_EMPID]" style="text-decorationnone;">approval~</a>
                         DECODE(0,0,2,0),
                         DECODE(0,0,SYSDATE),
                         '0');
          
            SELECT PKG_AFFIRM_EMAIL.GET_AFFIRMOR_LIST(OT_APPLY_TB_ROW.OT_TYPE_NO,
                                                      OT_APPLY_TB_ROW.PERSON_ID,
                                                      OT_APPLY_TB_ROW.OT_TYPE_CODE,
                                                      OT_APPLY_TB_ROW.OT_HOURS,
                                                      'zh') 
             INTO V_AFFIRM_STR 
             FROM DUAL;
                          
             V_AFFIRM_STR :=' INSERT INTO SY_AFFIRM_EMAIL A (SEQ,  AFFIRM_TYPE, APPLY_NO, APPLY_TYPE, APPLY_PERSON_ID,AFFIRM_PERSON_ID, TITLE, AFFIRM_LEVEL, AFFIRM_FLAG,AFFIRM_URL,ACTIVITY,CREATE_DATE,CREATED_IP,CREATED_BY,UPDATE_DATE,UPDATED_IP,UPDATED_BY,'||
                                    'APPLY_TYPE_CODE,APPLY_PERSON_INFO,APPLY_AFFIRM_FLAG,APPLY_FLAG,EMAIL_TITLE,EMAIL_CONTENT,SEND_FLAG,AFFIRM_DATE,READ_FLAG  ) ' ||
                                  ' SELECT ESS_AFFIRM_SEQ.NEXTVAL,'''||'1'||''','''||OT_APPLY_TB_ROW.APPLY_NO||''','''||OT_APPLY_TB_ROW.OT_TYPE_CODE||''','||V_PERSON_ID||', TB.AFFIRMOR_ID, '''||'OverTime Application('||'''||'''||OT_APPLY_TB_ROW.LOCAL_NAME||'''||'''||')[Date:'||'''||'''||OT_APPLY_TB_ROW.APPLY_OT_DATE||'''||'''||']'||''','||
                                         ' TB.AFFIRM_LEVEL, '''||'0'||''', DECODE('''||OT_APPLY_TB_ROW.OT_TYPE_NO||''','''||'31'||''','''||'/ess/infoApply/viewApprovaledOt'||''','''||'21'||''','''||'/ess/infoApply/viewApprovaledLeave'||''','''||'218197'||''','''||'/ess/infoApply/viewAttendanceEx'||'''), DECODE(TB.AFFIRM_LEVEL,0,3,0), '||
                                         '  SYSDATE, '''||''||''','||V_PERSON_ID||', SYSDATE,'''||''||''','||V_PERSON_ID||','''||OT_APPLY_TB_ROW.OT_TYPE_NO||''','''||OT_APPLY_TB_ROW.LOCAL_NAME||'''||'''||'/'||'''||'''||OT_APPLY_TB_ROW.POST_GRADE_NAME||''',14014306,0,'||
                                         '  '''||'?approval to remind??CHR?'||'''||GET_CODE_NAME('''||OT_APPLY_TB_ROW.OT_TYPE_CODE||''','''||'vi'||''') ||'''|| ' OverTime Application('||'''||'''||OT_APPLY_TB_ROW.LOCAL_NAME||'''||'''||')[Date:'||'''||'''||OT_APPLY_TB_ROW.APPLY_OT_DATE||'''||'''||']'||''', '||
                                         '  '''||''||''',DECODE(TB.AFFIRM_LEVEL,0,2,0),DECODE(TB.AFFIRM_LEVEL,0,SYSDATE),'''||'0'||''' FROM (' || V_AFFIRM_STR || ' ) TB ';
                                     
                  --DBMS_OUTPUT.PUT_LINE(V_AFFIRM_STR);          
      
                  EXECUTE IMMEDIATE V_AFFIRM_STR;
             
          END;  
        END LOOP;

        --数据上传成功，更新创建时间
        UPDATE ess_apply_ot SET CREATE_DATE = SYSDATE WHERE
               CREATE_DATE = TO_DATE('1990-01-14','YYYY-MM-DD')
               AND CREATED_BY = V_PERSON_ID;
        --数据上传成功，清理当前用户下的临时数据
        DELETE FROM ESS_OT_APPLY_TB_EXCEL_TEMP dd
          WHERE   UPLOAD_BY= V_PERSON_ID;

    END IF;
    --COMMIT;
    V_RET:='OK';
EXCEPTION
    WHEN OTHERS THEN
         V_RET := SQLCODE || '--ERROR: PKG_TEMPSALES_EXCEL_IMP.PR_IMPORT_TEMP_SALES_DATA -- ' || SQLERRM ;
         --V_RET :='F';
         ROLLBACK;
end PR_IMPORT_ESS_OT_DATA;

--裁决者验证,验证两个申请的裁决者是否完全一样
/**FUNCTION fn_checkAffirm(IN_PERSON_ID IN VARCHAR2,
         IN_APPLY_NO IN VARCHAR2,
         IN_APPLY_TYPE IN VARCHAR2,
         IN_APPLY_LENGTH IN VARCHAR2,
         IN_PERSON_ID2 IN VARCHAR2,
         IN_APPLY_NO2 IN VARCHAR2,
         IN_APPLY_TYPE2 IN VARCHAR2,
         IN_APPLY_LENGTH2 IN VARCHAR2)
  RETURN INT IS
  VAR_TOT NUMBER;
  V_AFFIRM1_SQL VARCHAR2(4000);
  V_AFFIRM2_SQL VARCHAR2(4000);
  V_SQL VARCHAR2(8000);
BEGIN
        SELECT get_affirmorlist_by_person_id(IN_APPLY_NO,IN_PERSON_ID,IN_APPLY_TYPE,IN_APPLY_LENGTH) INTO V_AFFIRM1_SQL FROM DUAL;
        SELECT get_affirmorlist_by_person_id(IN_APPLY_NO2,IN_PERSON_ID2,IN_APPLY_TYPE2,IN_APPLY_LENGTH2) INTO V_AFFIRM2_SQL FROM DUAL;

        V_SQL := ' SELECT COUNT(1) FROM ('|| V_AFFIRM1_SQL || ' MINUS ' || V_AFFIRM2_SQL ||') ';
        EXECUTE IMMEDIATE V_SQL
         INTO VAR_TOT;

  IF VAR_TOT > 0 THEN
    RETURN 0;
  ELSE
    RETURN 1;
  END IF;
EXCEPTION
   WHEN OTHERS
   THEN
      RETURN 0;
END fn_checkAffirm;**/
/*****************
验证字符串是否为日期类型
******************/
FUNCTION ISDATE(V_DATE IN VARCHAR2)
  RETURN INT IS
  val date;
  BEGIN
   val := TO_DATE(nvl(V_DATE,'a'),'YYYY-MM-DD HH24:MI');
   RETURN 1;
  EXCEPTION
  WHEN OTHERS THEN
    RETURN 0;
END ISDATE;
/*****************
验证字符串是否为日期类型
******************/
FUNCTION COMPOSE_DATE(V_DATE IN VARCHAR2,V_TIME IN VARCHAR2)
  RETURN DATE IS
  val date;
  BEGIN
   val := to_date(V_DATE || ' ' || V_TIME,'YYYY-MM-DD HH24:MI');
   RETURN val;
  EXCEPTION
  WHEN OTHERS THEN
    RETURN SYSDATE;
END COMPOSE_DATE;

/*****************
验证字符串是否为日期类型
******************/
FUNCTION COMPOSE_DATE_DATE(V_DATE IN DATE,V_TIME IN VARCHAR2)
  RETURN DATE IS
  val date;
  BEGIN
   val := to_date(TO_CHAR(V_DATE,'YYYY-MM-DD') || ' ' || V_TIME,'YYYY-MM-DD HH24:MI');
   RETURN val;
  EXCEPTION
  WHEN OTHERS THEN
    RETURN SYSDATE;
END COMPOSE_DATE_DATE;

end PKG_ESS_OT_EXCEL_IMP;
/

