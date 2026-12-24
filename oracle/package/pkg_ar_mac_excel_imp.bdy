CREATE OR REPLACE PACKAGE BODY "PKG_AR_MAC_EXCEL_IMP" IS
/******************************************************************************
     NAME:       PKG_AR_MAC_EXCEL_IMP
     PURPOSE:    漏刷卡信息excel导入处理

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2014-7-10    weizhengchen       1. Created this package body.
  /******************************************************************************/
procedure  PR_VALID_AR_MAC_DATA(
                  V_PERSON_ID IN VARCHAR2 ,
                  V_CPNY_ID IN VARCHAR2 ,
                  V_RET IN OUT VARCHAR2)
is
V_ERR_CODE   VARCHAR2(10);
V_ERR_CNT    NUMERIC(10);
BEGIN
      V_ERR_CODE:='OK';
      --初始化错误提示
      UPDATE AR_MAC_RECORDS_APPLY_TEMP A
         SET A.UPLOAD_ERROR_MSG='',
             A.RESULT_FLAG = 'N'
       WHERE A.CPNY_ID = V_CPNY_ID
         AND A.UPLOAD_BY= V_PERSON_ID;
      --去除数据中的空格
      UPDATE AR_MAC_RECORDS_APPLY_TEMP A
         SET A.EMPID=trim(A.EMPID),
             A.APPLY_NAME=trim(A.APPLY_NAME),
             A.APPLY_TIME=trim(A.APPLY_TIME),
             A.DOOR_TYPE=trim(A.DOOR_TYPE)
       WHERE A.CPNY_ID = V_CPNY_ID
         AND A.UPLOAD_BY= V_PERSON_ID ;
      --上传数据重复数据检查
      UPDATE AR_MAC_RECORDS_APPLY_TEMP A
         SET A.UPLOAD_ERROR_MSG=A.UPLOAD_ERROR_MSG||'[上传数据重复]',
             A.RESULT_FLAG = 'E'
       WHERE A.CPNY_ID = V_CPNY_ID
         AND A.UPLOAD_BY= V_PERSON_ID
         AND (EMPID,APPLY_NAME,APPLY_DATE,APPLY_TIME,DOOR_TYPE,REMARK) IN (
         SELECT B.EMPID,B.APPLY_NAME,B.APPLY_DATE,B.APPLY_TIME,B.DOOR_TYPE,B.REMARK
                 FROM AR_MAC_RECORDS_APPLY_TEMP B
                WHERE B.CPNY_ID = V_CPNY_ID
                AND B.UPLOAD_BY= V_PERSON_ID
                 GROUP BY B.EMPID,B.APPLY_NAME,B.APPLY_DATE,B.APPLY_TIME,B.DOOR_TYPE,B.REMARK
                 HAVING COUNT(1)>1
                 );

    --1:员工号验证
    UPDATE AR_MAC_RECORDS_APPLY_TEMP A
         SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[社号不存在]',
             A.RESULT_FLAG = 'E'
       WHERE A.CPNY_ID = V_CPNY_ID
         AND A.UPLOAD_BY= V_PERSON_ID
         AND NOT EXISTS (SELECT 1
                           FROM HR_EMPLOYEE HR
                          WHERE HR.EMPID = A.EMPID
                           AND HR.CPNY_ID = V_CPNY_ID );

    --1:权限不足
    UPDATE AR_MAC_RECORDS_APPLY_TEMP A
         SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[此社号不在你的管辖范围内]',
             A.RESULT_FLAG = 'E'
       WHERE A.CPNY_ID = V_CPNY_ID
         AND A.UPLOAD_BY= V_PERSON_ID
         AND NOT EXISTS (SELECT 1
                           FROM HR_EMPLOYEE HR
                          WHERE HR.EMPID = A.EMPID
                           AND (EXISTS (
                               SELECT 1 FROM AR_SUPERVISOR_INFO AR
                               WHERE AR.PERSON_ID = V_PERSON_ID
                               AND HR.DEPTNO = AR.DEPTNO
                           ) OR HR.PERSON_ID = V_PERSON_ID )
                           AND ( EXISTS (
                               SELECT 1 FROM AR_SUPERVISOR_EMPTYPE_INFO AR
                               WHERE AR.PERSON_ID = V_PERSON_ID
                               AND HR.EMP_TYPE_CODE = AR.EMP_TYPE_CODE
                           ) OR HR.PERSON_ID = V_PERSON_ID ) );
    --2:类型验证
    UPDATE AR_MAC_RECORDS_APPLY_TEMP A
         SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[进出门类型不合法]',
             A.RESULT_FLAG = 'E'
       WHERE A.CPNY_ID = V_CPNY_ID
         AND A.UPLOAD_BY= V_PERSON_ID
         AND NOT EXISTS (SELECT 1
                           FROM DUAL
                          WHERE A.DOOR_TYPE = 'IN' OR A.DOOR_TYPE = 'OUT' );

    --日期验证
    UPDATE AR_MAC_RECORDS_APPLY_TEMP A
         SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[刷卡时间不合法]',
             A.RESULT_FLAG = 'E'
       WHERE A.CPNY_ID = V_CPNY_ID
         AND A.UPLOAD_BY= V_PERSON_ID
         AND ISDATE(TO_CHAR(APPLY_DATE,'YYYY-MM-DD') || ' ' || APPLY_TIME) = 0;


        --重复申请验证
        UPDATE AR_MAC_RECORDS_APPLY_TEMP A
             SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[与已有申请重复]',
                 A.RESULT_FLAG = 'E'
           WHERE A.CPNY_ID = V_CPNY_ID
             AND A.UPLOAD_BY= V_PERSON_ID
             AND EXISTS (
                  SELECT 1
                    FROM AR_MAC_RECORDS_APPLY AP,
                         HR_EMPLOYEE HR
                   WHERE AP.PERSON_ID = HR.PERSON_ID
                     AND A.EMPID = HR.EMPID
                     AND A.CPNY_ID = HR.CPNY_ID
                     AND A.CPNY_ID = V_CPNY_ID
                     AND AFFIRM_FLAG NOT IN ( '2','3')
                     AND AP.APPLY_DATE = TO_CHAR(A.APPLY_DATE,'YYYY-MM-DD')
                     AND AP.R_TIME = COMPOSE_DATE(A.APPLY_DATE, A.APPLY_TIME)
                     AND AP.DOOR_TYPE = A.DOOR_TYPE
                  UNION ALL
                  SELECT 1
                    FROM AR_MAC_RECORDS_APPLY AP,
                         AR_MAC_RECORDS_APPLY_BATCH BAT,
                         HR_EMPLOYEE HR
                   WHERE AP.RECORD_NO = BAT.BATCH_RECORD_NO
                     AND BAT.PERSON_ID = HR.PERSON_ID
                     AND A.EMPID = HR.EMPID
                     AND A.CPNY_ID = HR.CPNY_ID
                     AND A.CPNY_ID = V_CPNY_ID
                     AND AP.AFFIRM_FLAG NOT IN ( '2','3')
                     AND BAT.APPLY_DATE = TO_CHAR(A.APPLY_DATE,'YYYY-MM-DD')
                     AND BAT.R_TIME = COMPOSE_DATE(A.APPLY_DATE, A.APPLY_TIME)
                     AND BAT.DOOR_TYPE = A.DOOR_TYPE
             );

    --追溯申请日期判断
    UPDATE AR_MAC_RECORDS_APPLY_TEMP A
         SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') ||
             AR_VALID_LASTMONTH((SELECT PERSON_ID FROM HR_EMPLOYEE WHERE CPNY_ID = V_CPNY_ID AND EMPID = A.EMPID),
                                        V_CPNY_ID,TO_CHAR(APPLY_DATE,'YYYY-MM-DD')),
             A.RESULT_FLAG = 'E'
       WHERE A.CPNY_ID = V_CPNY_ID
         AND A.UPLOAD_BY= V_PERSON_ID
         AND AR_VALID_LASTMONTH((SELECT PERSON_ID FROM HR_EMPLOYEE WHERE CPNY_ID = V_CPNY_ID AND EMPID = A.EMPID),
                                        V_CPNY_ID,TO_CHAR(APPLY_DATE,'YYYY-MM-DD')) <> 'OK';

       --结果返回
       SELECT COUNT(1)
         INTO V_ERR_CNT
         FROM AR_MAC_RECORDS_APPLY_TEMP A
        WHERE A.CPNY_ID = V_CPNY_ID
         AND A.UPLOAD_BY= V_PERSON_ID
         AND A.RESULT_FLAG ='E'
         ;
        IF V_ERR_CNT > 0 THEN
           V_ERR_CODE:='NG';
        ELSE
           V_ERR_CODE:='OK';
        END IF;

    v_ret:=V_ERR_CODE;
EXCEPTION
    WHEN OTHERS THEN
        v_ret := SQLCODE || '--ERROR: PKG_AR_MAC_EXCEL_IMP.PR_VALID_AR_MAC_DATA -- ' || SQLERRM ;
end PR_VALID_AR_MAC_DATA;
/******************************************************
Desc: 休假数据结果导入
*******************************************************/
procedure  PR_IMPORT_AR_MAC_DATA(
                  V_PERSON_ID IN VARCHAR2 ,
                  V_CPNY_ID IN VARCHAR2 ,
                  V_RET IN OUT VARCHAR2)
is
V_VALID_FLAG VARCHAR2(10);
V_ERR_CODE   VARCHAR2(10);
V_APPLY_NO   VARCHAR2(20);
V_BATCH_APPLY_NO VARCHAR2(20);
V_PERSONID   VARCHAR2(10);
V_COUNT   NUMBER:=0;
V_INDEX   NUMBER:=0;
V_SQL   VARCHAR2(5000);
  --定义导入数据游标
  CURSOR BATCH_LEAVE_APPLY IS
    SELECT T.PERSON_ID,T.RECORD_NO
       FROM AR_MAC_RECORDS_APPLY_BATCH T
      WHERE CREATE_DATE = TO_DATE('1990-01-14','YYYY-MM-DD')
        AND T.BATCH_RECORD_NO IS NULL;
BEGIN
    V_ERR_CODE:='';
    --数据验证
    PR_VALID_AR_MAC_DATA(V_PERSON_ID, V_CPNY_ID, V_RET);
    V_VALID_FLAG :=V_RET;
    IF V_VALID_FLAG != 'OK' THEN
       V_ERR_CODE := 'NG';
    ELSE
      INSERT INTO AR_MAC_RECORDS_APPLY_BATCH
                (RECORD_NO,
                 CPNY_ID,
                 PERSON_ID,
                 DOOR_TYPE,
                 R_TIME,
                 APPLY_DATE,
                 REMARK,
                 CREATE_DATE,
                 CREATED_BY,
                 ACTIVITY,
                 LASTMONTH_YN)
          (SELECT  AR_MAC_RECORDS_APPLY_SEQ.NEXTVAL,
                   T.CPNY_ID,
                   HR.PERSON_ID,
                   T.DOOR_TYPE,
                   COMPOSE_DATE(T.APPLY_DATE, T.APPLY_TIME),
                   TO_CHAR(T.APPLY_DATE,'YYYY-MM-DD'),
                   T.REMARK,
                   TO_DATE('1990-01-14','YYYY-MM-DD'),
                   T.UPLOAD_BY,
                   1,
                   AR_LASTMONTH_YN(HR.PERSON_ID,T.CPNY_ID,TO_CHAR(T.APPLY_DATE,'YYYY-MM-DD'))
              FROM AR_MAC_RECORDS_APPLY_TEMP T,
                   HR_EMPLOYEE HR
             WHERE T.EMPID = HR.EMPID
               AND T.CPNY_ID = V_CPNY_ID
               AND T.CPNY_ID = HR.CPNY_ID
               AND T.UPLOAD_BY= V_PERSON_ID
               AND T.RESULT_FLAG = 'N');
        --导入数据分组，决裁者一样的分配相同的apply_no
        SELECT COUNT(1) INTO V_COUNT FROM AR_MAC_RECORDS_APPLY_BATCH
               WHERE CREATE_DATE = TO_DATE('1990-01-14','YYYY-MM-DD')
               AND created_by = V_PERSON_ID
               AND BATCH_RECORD_NO IS NULL;
        --一次导入分配一个相同的批次号
        SELECT AR_MAC_RECORDS_APPLY_SEQ.nextval INTO V_BATCH_APPLY_NO FROM DUAL;
        WHILE V_COUNT > 0 LOOP
          V_INDEX := 0;
          SELECT AR_MAC_RECORDS_APPLY_SEQ.nextval INTO V_APPLY_NO FROM DUAL;
          FOR AR_MAC_APPLY_ROW IN BATCH_LEAVE_APPLY LOOP
            IF V_INDEX = 0 THEN
              UPDATE AR_MAC_RECORDS_APPLY_BATCH SET BATCH_RECORD_NO = V_APPLY_NO WHERE RECORD_NO = AR_MAC_APPLY_ROW.RECORD_NO;
              V_PERSONID := AR_MAC_APPLY_ROW.PERSON_ID;
            ELSE
              IF fn_checkAffirm(V_PERSONID,'218294',
                AR_MAC_APPLY_ROW.PERSON_ID,'218294') = 1 THEN
                 UPDATE AR_MAC_RECORDS_APPLY_BATCH SET BATCH_RECORD_NO = V_APPLY_NO WHERE RECORD_NO = AR_MAC_APPLY_ROW.RECORD_NO;
              END IF;
            END IF;
            V_INDEX := V_INDEX + 1;
          END LOOP;
          --按分组后的apply_no 插入决裁者
                  SELECT get_affirmorlist_by_person_id('218294',V_PERSONID,'','')
                   INTO V_SQL FROM DUAL;
                  V_SQL :=' INSERT INTO ESS_AFFIRM A (ESS_AFFIRM_NO,  APPLY_NO, AFFIRM_FLAG, AFFIRM_LEVEL, AFFIRMOR_ID, ' ||
                  ' CREATE_DATE, CREATED_BY, ACTIVITY, APPLY_TYPE  ) ' ||
                  ' SELECT ESS_AFFIRM_SEQ.NEXTVAL, :V_APPLY_NO,0,TB.AFFIRM_LEVEL, TB.AFFIRMOR_ID, SYSDATE, :V_PERSON_ID,1,218294 ' ||
                  ' FROM ( ' || V_SQL || ' ) TB ';
                  EXECUTE IMMEDIATE V_SQL
                  USING V_APPLY_NO,V_PERSONID;
          --按分好组的休假提取apply_no 插入休假表中
          INSERT INTO AR_MAC_RECORDS_APPLY
                (RECORD_NO,
                 CPNY_ID,
                 PERSON_ID,
                 AFFIRM_FLAG,
                 APPLY_DATE,
                 CURRENT_AFFIRM_ID,
                 CREATE_DATE,
                 CREATED_BY,
                 ACTIVITY,
                 BATCH_YN,
                 BATCH_RECORD_NO)
              VALUES
                (V_APPLY_NO,
                 V_CPNY_ID,
                 V_PERSON_ID,
                 -1,
                 TO_CHAR(SYSDATE,'YYYY-MM-DD'),
                 (SELECT AFFIRMOR_ID FROM ESS_AFFIRM B
                   WHERE B.APPLY_NO = V_APPLY_NO
                     AND B.APPLY_TYPE = '218294'
                     AND B.AFFIRM_LEVEL = 1),
                 TO_DATE('1990-01-14','YYYY-MM-DD'),
                 V_PERSON_ID,
                 1,
                 'Y',
                 V_BATCH_APPLY_NO);

          SELECT COUNT(1) INTO V_COUNT
            FROM AR_MAC_RECORDS_APPLY_BATCH
           WHERE CREATE_DATE = TO_DATE('1990-01-14','YYYY-MM-DD')
             AND CREATED_BY = V_PERSON_ID
             AND BATCH_RECORD_NO IS NULL;
        END LOOP;
        --数据上传成功，更新创建时间
        UPDATE AR_MAC_RECORDS_APPLY SET CREATE_DATE = SYSDATE
         WHERE CREATE_DATE = TO_DATE('1990-01-14','YYYY-MM-DD')
               AND CREATED_BY = V_PERSON_ID;
        UPDATE AR_MAC_RECORDS_APPLY_BATCH SET CREATE_DATE = SYSDATE
         WHERE CREATE_DATE = TO_DATE('1990-01-14','YYYY-MM-DD')
               AND CREATED_BY = V_PERSON_ID;
        --数据上传成功，清理当前用户下的临时数据
        DELETE FROM AR_MAC_RECORDS_APPLY_TEMP
          WHERE CPNY_ID = V_CPNY_ID
            AND UPLOAD_BY= V_PERSON_ID;

        V_ERR_CODE:='OK';
    END IF;
    V_RET:=V_ERR_CODE;
EXCEPTION
    WHEN OTHERS THEN
         V_RET := SQLCODE || '--ERROR: PKG_AR_MAC_EXCEL_IMP.PR_IMPORT_AR_MAC_DATA -- ' || SQLERRM ;
         ROLLBACK;
end PR_IMPORT_AR_MAC_DATA;

--裁决者验证,验证两个申请的裁决者是否完全一样
FUNCTION fn_checkAffirm(IN_PERSON_ID IN VARCHAR2,
         IN_APPLY_NO IN VARCHAR2,
         IN_PERSON_ID2 IN VARCHAR2,
         IN_APPLY_NO2 IN VARCHAR2)
  RETURN INT IS
  VAR_TOT NUMBER;
  V_AFFIRM1_SQL VARCHAR2(4000);
  V_AFFIRM2_SQL VARCHAR2(4000);
  V_SQL VARCHAR2(8000);
BEGIN
        SELECT get_affirmorlist_by_person_id(IN_APPLY_NO,IN_PERSON_ID,'','') INTO V_AFFIRM1_SQL FROM DUAL;
        SELECT get_affirmorlist_by_person_id(IN_APPLY_NO2,IN_PERSON_ID2,'','') INTO V_AFFIRM2_SQL FROM DUAL;

        V_SQL := ' SELECT COUNT(1) FROM ('|| V_AFFIRM1_SQL || ' MINUS ' || V_AFFIRM2_SQL ||') ';
        EXECUTE IMMEDIATE V_SQL
         INTO VAR_TOT;

  IF VAR_TOT > 0 THEN
    RETURN 0;
  ELSE
    V_SQL := ' SELECT COUNT(1) FROM ('|| V_AFFIRM2_SQL || ' MINUS ' || V_AFFIRM1_SQL ||') ';
        EXECUTE IMMEDIATE V_SQL
         INTO VAR_TOT;
    IF VAR_TOT > 0 THEN
      RETURN 0;
    ELSE
      RETURN 1;
    END IF;
  END IF;
EXCEPTION
   WHEN OTHERS
   THEN
      RETURN 0;
END fn_checkAffirm;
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
/*************************
验证字符串是否为日期类型
**************************/
FUNCTION COMPOSE_DATE(V_DATE IN DATE,V_TIME IN VARCHAR2)
  RETURN DATE IS
  val date;
  BEGIN
   val := to_date(to_char(V_DATE,'yyyy-mm-dd') || ' ' || V_TIME,'YYYY-MM-DD HH24:MI');
   RETURN val;
  EXCEPTION
  WHEN OTHERS THEN
    RETURN SYSDATE;
END COMPOSE_DATE;

end PKG_AR_MAC_EXCEL_IMP;
/

