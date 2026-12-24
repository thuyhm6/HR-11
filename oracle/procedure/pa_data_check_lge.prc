CREATE OR REPLACE PROCEDURE "PA_DATA_CHECK_LGE" (IN_CPNY_ID   VARCHAR2,
                                              IN_PAMONTH   VARCHAR2,
                                              V_OUTPUT_STR OUT VARCHAR2)
  AUTHID CURRENT_USER IS

  /******************************************************************************


  ******************************************************************************/
  /*
  --定义法人月别出现代码的游标，参数1：法人ID，参数2：工资月
  CURSOR CUR_INFO IS
    SELECT T.SUBSD_CD, T.PAYMNT_MON, T.EMPNO, T.PAY_CD
      FROM DATA_CHECK_PAY_HIST T
     WHERE T.SUBSD_CD = IN_CPNY_ID
       AND T.PAYMNT_MON = IN_PAMONTH
    UNION
    SELECT T.SUBSD_CD, T.PAYMNT_MON, T.EMPNO, T.PAY_CD
      FROM PAY_PAY_HIST T
     WHERE T.SUBSD_CD = IN_CPNY_ID
       AND T.PAYMNT_MON = IN_PAMONTH;
       */

BEGIN

  --删除已存在数据
  BEGIN
    DELETE FROM PA_CHECK_DATE_INFO P
     WHERE P.CPNY_ID = IN_CPNY_ID
       AND P.PA_MONTH = IN_PAMONTH;

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      V_OUTPUT_STR := '删除已存在数据失败';
  END;

  --插入对比数据
  BEGIN
    INSERT INTO PA_CHECK_DATE_INFO
      (CPNY_ID,
       EMPID,
       PA_MONTH,
       PAY_CD,
       PAYMNT_AMT1,
       PAYMNT_AMT2,
       AMT_VALUE,
       REMARK,
       CREATE_DATE,
       CREATED_BY,
       ACTIVITY)
      SELECT A.SUBSD_CD,
             A.EMPNO,
             A.PAYMNT_MON,
             A.PAY_CD,
             GET_PA_MAP_VALUE(A.SUBSD_CD,
                              A.PAYMNT_MON,
                              A.EMPNO,
                              A.PAY_CD,
                              '1'),
             GET_PA_MAP_VALUE(A.SUBSD_CD,
                              A.PAYMNT_MON,
                              A.EMPNO,
                              A.PAY_CD,
                              '2'),
             GET_PA_MAP_VALUE(A.SUBSD_CD,
                              A.PAYMNT_MON,
                              A.EMPNO,
                              A.PAY_CD,
                              '1') -
             GET_PA_MAP_VALUE(A.SUBSD_CD,
                              A.PAYMNT_MON,
                              A.EMPNO,
                              A.PAY_CD,
                              '2'),
             '',
             SYSDATE,
             'SYS',
             1
        FROM (SELECT T.SUBSD_CD, T.PAYMNT_MON, T.EMPNO, T.PAY_CD
                FROM DATA_CHECK_PAY_HIST T
               WHERE T.SUBSD_CD = IN_CPNY_ID
                 AND T.PAYMNT_MON = IN_PAMONTH
              UNION
              SELECT T.SUBSD_CD, T.PAYMNT_MON, T.EMPNO, T.PAY_CD
                FROM PAY_PAY_HIST T
               WHERE T.SUBSD_CD = IN_CPNY_ID
                 AND T.PAYMNT_MON = IN_PAMONTH) A;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      V_OUTPUT_STR := '数据插入失败';
  END;

  --删除新老系统中值都为0的数据
  BEGIN
    DELETE FROM PA_CHECK_DATE_INFO P
     WHERE P.CPNY_ID = IN_CPNY_ID
       AND P.PA_MONTH = IN_PAMONTH
       AND P.PAYMNT_AMT1 = 0
       AND P.PAYMNT_AMT2 = 0;

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      V_OUTPUT_STR := '删除新老系统中值都为0的数据失败';
  END;

  V_OUTPUT_STR := IN_CPNY_ID || '法人' || IN_PAMONTH || '月工资，新旧系统对比数据更新成功';
  COMMIT;

END;
/

