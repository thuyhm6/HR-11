CREATE OR REPLACE PROCEDURE "AR_DETAIL_LASTMONTH_CAL_P" (IN_SDATE        VARCHAR2,
                                              IN_EDATE        VARCHAR2,
                                              IN_CALTYPE      VARCHAR2, --'supervisor'/'dept'/'emp'
                                              IN_SUPERVISORID VARCHAR2,
                                              IN_DEPTNO       VARCHAR2,
                                              IN_SONDEPTYN    VARCHAR2, --部门别计算时是否包含部门的子部门YES/NO
                                              IN_CPNY_ID      VARCHAR2,
                                              IN_TYPE         VARCHAR2,-- DAY / NIGHT / ALL
                                              IN_EMPID        IN  VARCHAR2,
                                              IN_OUT_STR    OUT VARCHAR2
                                              )
  AUTHID CURRENT_USER IS
  VAR_DATE_COUNT INT := 0;
  VAR_FAIL_COUNT INT := 0;
  VAR_EMP_COUNT  INT := 0;
  VAR_OUTSTR     VARCHAR2(100) := NULL;
  VAR_TIME       DATE := SYSDATE;
  NO_PERMIT EXCEPTION;

  /******************************************************************************
     NAME    :    -- AR_DETAIL_LASTMONTH_CAL_P  计算追溯 加班休假！！！
     PURPOSE :    -- 按不同权限类型,进行人员筛选,然后按个人别进行考勤明细计算



  ******************************************************************************/


  -- 定义开始日期到结束日期间的日期游标
  CURSOR CUR_DATE IS
    SELECT TO_CHAR(DDATE, 'YYYY/MM/DD') AR_DATE_STR
      FROM AR_CALENDER
     WHERE DDATE BETWEEN TO_DATE(IN_SDATE, 'YYYY-MM-DD') AND
           TO_DATE(IN_EDATE, 'YYYY-MM-DD')
       AND CPNY_ID = IN_CPNY_ID
     ORDER BY DDATE;

  --定义考勤员可以管理的人员的游标，参数1：考勤员ID，参数2：考勤日期
  CURSOR CUR_EMP_SUPERVISOR(CUR_IN_SUPERVISORID VARCHAR2,
                            CUR_IN_AR_DATE_STR  VARCHAR2) IS
    SELECT HR_EMPLOYEE.PERSON_ID, HR_EMPLOYEE.LOCAL_NAME
      FROM HR_EMPLOYEE, AR_SUPERVISOR_INFO
     WHERE HR_EMPLOYEE.DEPTNO = AR_SUPERVISOR_INFO.DEPTNO
       AND AR_SUPERVISOR_INFO.PERSON_ID = CUR_IN_SUPERVISORID
       AND (HR_EMPLOYEE.DATE_LEFT IS NULL OR
           HR_EMPLOYEE.DATE_LEFT >=
           TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD'));

  --定义该部门下（不包含该部门的子部门）包含的人员的游标，参数1：部门ID，参数2：考勤日期
  CURSOR CUR_EMP_DEPT(CUR_IN_DEPTNO VARCHAR2, CUR_IN_AR_DATE_STR VARCHAR2) IS
    SELECT HR_EMPLOYEE.PERSON_ID, HR_EMPLOYEE.LOCAL_NAME
      FROM HR_EMPLOYEE
     WHERE HR_EMPLOYEE.DEPTNO = CUR_IN_DEPTNO
       AND (HR_EMPLOYEE.DATE_LEFT IS NULL OR
           HR_EMPLOYEE.DATE_LEFT >=
           TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD'));

    --定义该部门下（包含该部门的子部门）包含的人员的游标，参数1：部门ID，参数2：考勤日期
  CURSOR CUR_EMP_DEPT_SONS(CUR_IN_DEPTNO      VARCHAR2,
                           CUR_IN_AR_DATE_STR VARCHAR2) IS
    SELECT HR_EMPLOYEE.PERSON_ID, HR_EMPLOYEE.LOCAL_NAME
      FROM HR_EMPLOYEE
     WHERE HR_EMPLOYEE.DEPTNO IN
           (SELECT DEPTNO
              FROM HR_DEPARTMENT
             START WITH DEPTNO = CUR_IN_DEPTNO
            CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO)
       AND (HR_EMPLOYEE.DATE_LEFT IS NULL OR
           HR_EMPLOYEE.DATE_LEFT >=
           TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD'));
BEGIN
  CASE UPPER(IN_CALTYPE)
    WHEN 'SUPERVISOR' -------------考勤员别日考勤明晰计算：循环计算每一天每个人的的日考勤-------------
     THEN
      FOR DATE_ROW IN CUR_DATE LOOP
        BEGIN

          VAR_EMP_COUNT := 0;
          FOR EMP_ROW IN CUR_EMP_SUPERVISOR(IN_SUPERVISORID,
                                            DATE_ROW.AR_DATE_STR) LOOP

              BEGIN
               ar_detail_lastmonth_calculate(EMP_ROW.PERSON_ID,
                                      DATE_ROW.AR_DATE_STR,
                                      VAR_OUTSTR);
              EXCEPTION
                WHEN OTHERS THEN
                  -- 自定义可以传达到客户端的专有错误
                  RAISE_APPLICATION_ERROR(-20101,
                                          '员工 [' || EMP_ROW.LOCAL_NAME ||EMP_ROW.PERSON_ID ||
                                          '] 计算发生异常',
                                          TRUE);
              END;

            VAR_EMP_COUNT := VAR_EMP_COUNT + 1;
          END LOOP;
          VAR_DATE_COUNT := VAR_DATE_COUNT + 1;
        EXCEPTION
          WHEN NO_PERMIT
           THEN
            VAR_FAIL_COUNT := VAR_FAIL_COUNT + 1;
        END;
      END LOOP;

      IN_OUT_STR := TO_CHAR(VAR_EMP_COUNT) || ' 位员工 ' ||
                     TO_CHAR(VAR_DATE_COUNT) || ' 天考勤计算完成, 用时 ' ||
                     TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                     ' 秒. ';
      IF VAR_FAIL_COUNT <> 0 THEN
        IN_OUT_STR := IN_OUT_STR || '<font color="Red">由于部分日考勤已经锁定，' ||
                       TO_CHAR(VAR_FAIL_COUNT) || '天考勤未能进行计算.</font>';
      END IF;

    WHEN 'DEPT' ------------------部门别日考勤明晰计算-----------------------
     THEN
      FOR DATE_ROW IN CUR_DATE LOOP
        BEGIN
          /*
          IF GET_DAILY_STATUS(date_row.ar_date_str,in_cpny_id) = 1 THEN -- 验证该天日考勤是否已经锁定
             RAISE NO_PERMIT;
          END IF;
          */
          VAR_EMP_COUNT := 0;
          IF IN_SONDEPTYN = 'YES' THEN
            ---------------进行部门明细计算，包含该部门的子部门-----------------
            FOR EMP_ROW IN CUR_EMP_DEPT_SONS(IN_DEPTNO,
                                             DATE_ROW.AR_DATE_STR) LOOP

                BEGIN
                  --分夜班后者白班计算 或者所有
                  IF GET_AR_EMPSHIFT_DAYNIGHT( EMP_ROW.PERSON_ID, DATE_ROW.AR_DATE_STR,IN_CPNY_ID) = IN_TYPE
                     OR IN_TYPE ='ALL'
                   THEN
                      ar_detail_lastmonth_calculate(EMP_ROW.PERSON_ID,
                                        DATE_ROW.AR_DATE_STR,
                                        VAR_OUTSTR);
                    END IF;
                EXCEPTION
                  WHEN OTHERS THEN
                    RAISE_APPLICATION_ERROR(-20101,
                                            '员工 [' || EMP_ROW.LOCAL_NAME ||
                                            '] 计算发生异常',
                                            TRUE);
                END;

            END LOOP;
          ELSE
            ---------------进行部门明细计算，不包含该部门的子部门-----------------
            FOR EMP_ROW IN CUR_EMP_DEPT(IN_DEPTNO, DATE_ROW.AR_DATE_STR) LOOP

                BEGIN
                  ar_detail_lastmonth_calculate(EMP_ROW.PERSON_ID,
                                        DATE_ROW.AR_DATE_STR,
                                        VAR_OUTSTR);
                EXCEPTION
                  WHEN OTHERS THEN
                    RAISE_APPLICATION_ERROR(-20101,
                                            '员工 [' || EMP_ROW.LOCAL_NAME ||
                                            '] 计算发生异常',
                                            TRUE);
                END;

            END LOOP;
          END IF;

          VAR_DATE_COUNT := VAR_DATE_COUNT + 1;

        EXCEPTION
          WHEN NO_PERMIT -- 如果当天考勤已经锁定不做任何处理
           THEN
            VAR_FAIL_COUNT := VAR_FAIL_COUNT + 1;
        END;
      END LOOP;
      IN_OUT_STR := TO_CHAR(VAR_EMP_COUNT) || ' 位员工 ' ||
                     TO_CHAR(VAR_DATE_COUNT) || ' 天考勤计算完成, 用时 ' ||
                     TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                     ' 秒. ';
      IF VAR_FAIL_COUNT <> 0 THEN
        IN_OUT_STR := IN_OUT_STR || '<font color="Red">由于部分日考勤已经锁定，' ||
                       TO_CHAR(VAR_FAIL_COUNT) || '天考勤未能进行计算.</font>';
      END IF;

    WHEN 'EMP' ------------------员工别日考勤明晰计算-----------------------------
     THEN
      FOR DATE_ROW IN CUR_DATE LOOP
        BEGIN
          /*
          IF GET_DAILY_STATUS(date_row.ar_date_str, in_cpny_id) = 1 THEN -- 验证该天日考勤是否已经锁定
             RAISE NO_PERMIT;
          END IF;
          */

            BEGIN
              ar_detail_lastmonth_calculate(IN_EMPID,
                                    DATE_ROW.AR_DATE_STR,
                                    VAR_OUTSTR);
            EXCEPTION
              WHEN OTHERS THEN
                RAISE_APPLICATION_ERROR(-20101, '员工计算发生异常', TRUE);
            END;

        EXCEPTION
          WHEN NO_PERMIT -- 如果当天考勤已经锁定不做任何处理
           THEN
            VAR_FAIL_COUNT := VAR_FAIL_COUNT + 1;
        END;
      END LOOP;
      IN_OUT_STR := TO_CHAR(VAR_DATE_COUNT) || ' 天考勤计算完成, 用时 ' ||
                     TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                     ' 秒. ';
      IF VAR_FAIL_COUNT <> 0 THEN
        IN_OUT_STR := IN_OUT_STR || '<font color="Red">由于部分日考勤已经锁定，' ||
                       TO_CHAR(VAR_FAIL_COUNT) || '天考勤未能进行计算.</font>';
      END IF;
  END CASE;
EXCEPTION
  WHEN CASE_NOT_FOUND THEN
    RAISE_APPLICATION_ERROR(-20101, '无效计算类型,计算失败');
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20101, '未指定的错误', TRUE);
END;
/

