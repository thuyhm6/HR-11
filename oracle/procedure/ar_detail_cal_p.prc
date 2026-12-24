CREATE OR REPLACE PROCEDURE "AR_DETAIL_CAL_P"(IN_SDATE        VARCHAR2,
                                              IN_EDATE        VARCHAR2,
                                              IN_CALTYPE      VARCHAR2, --'supervisor'/'dept'/'emp'
                                              IN_SUPERVISORID VARCHAR2,
                                              IN_DEPTNO       VARCHAR2,
                                              IN_SONDEPTYN    VARCHAR2, --部门别计算时是否包含部门的子部门YES/NO
                                              IN_CPNY_ID      VARCHAR2,
                                              IN_TYPE         VARCHAR2, -- DAY / NIGHT / ALL
                                              INOUT_EMPID     IN OUT VARCHAR2)
  AUTHID CURRENT_USER IS
  VAR_DATE_COUNT INT := 0;
  VAR_FAIL_COUNT INT := 0;
  VAR_EMP_COUNT  INT := 0;
  VAR_OUTSTR     VARCHAR2(1000) := NULL;
  VAR_EMP_ID     VARCHAR2(1000) := NULL;
  VAR_TIME       DATE := SYSDATE;
  NO_PERMIT EXCEPTION;

  /******************************************************************************
     NAME    :    -- AR_DETAIL_CAL
     PURPOSE :    -- 按不同权限类型,进行人员筛选,然后按个人别进行考勤明细计算
     IMPUT   :    -- v_str
     OUTPUT  :    -- inout_empid 计算时间和人数,或者计算失败原因
     Author  :    -- system
     CreateDate : -- 2011-12-29 15:38:08
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
  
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
    SELECT HR_EMPLOYEE.PERSON_ID, HR_EMPLOYEE.LOCAL_NAME, HR_EMPLOYEE.EMPID
      FROM HR_EMPLOYEE, AR_SUPERVISOR_INFO
     WHERE HR_EMPLOYEE.DEPTNO = AR_SUPERVISOR_INFO.DEPTNO
       AND AR_SUPERVISOR_INFO.PERSON_ID = CUR_IN_SUPERVISORID
       AND (HR_EMPLOYEE.DATE_LEFT IS NULL OR
           HR_EMPLOYEE.DATE_LEFT >=
           TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD'));

  --定义该部门下（不包含该部门的子部门）包含的人员的游标，参数1：部门ID，参数2：考勤日期
  CURSOR CUR_EMP_DEPT(CUR_IN_DEPTNO VARCHAR2, CUR_IN_AR_DATE_STR VARCHAR2) IS
    SELECT HR_EMPLOYEE.PERSON_ID, HR_EMPLOYEE.LOCAL_NAME, HR_EMPLOYEE.EMPID
      FROM HR_EMPLOYEE
     WHERE HR_EMPLOYEE.DEPTNO = CUR_IN_DEPTNO
       AND (HR_EMPLOYEE.DATE_LEFT IS NULL OR
           HR_EMPLOYEE.DATE_LEFT >=
           TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD'))
       AND HR_EMPLOYEE.CPNY_ID = IN_CPNY_ID;

  --定义该部门下（包含该部门的子部门）包含的人员的游标，参数1：部门ID，参数2：考勤日期
  CURSOR CUR_EMP_DEPT_SONS(CUR_IN_DEPTNO      VARCHAR2,
                           CUR_IN_AR_DATE_STR VARCHAR2) IS
    SELECT HR_EMPLOYEE.PERSON_ID, HR_EMPLOYEE.LOCAL_NAME, HR_EMPLOYEE.EMPID
      FROM HR_EMPLOYEE
     WHERE HR_EMPLOYEE.DEPTNO IN
           (SELECT DEPTNO
              FROM HR_DEPARTMENT
             START WITH DEPTNO = CUR_IN_DEPTNO
            CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO)
       AND (HR_EMPLOYEE.DATE_LEFT IS NULL OR
           HR_EMPLOYEE.DATE_LEFT >=
           TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD'))
       AND HR_EMPLOYEE.CPNY_ID = IN_CPNY_ID;

BEGIN
  DBMS_OUTPUT.ENABLE(buffer_size => null);
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  --- DBMS_OUTPUT.PUT_LINE('游标定义完成用时 '||TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||  ' 秒. ');

  CASE UPPER(IN_CALTYPE)
    WHEN 'SUPERVISOR' -------------考勤员别日考勤明晰计算：循环计算每一天每个人的的日考勤-------------
     THEN
      FOR DATE_ROW IN CUR_DATE LOOP
        BEGIN
          --IF GET_LOCK_STATUS(date_row.ar_date_str, IN_CPNY_ID) = 1 THEN -- 验证该天日考勤是否已经锁定
          /*IF GET_DAILY_STATUS(date_row.ar_date_str, IN_CPNY_ID) = 1 THEN -- 验证该天日考勤是否已经锁定
               RAISE NO_PERMIT;
            END IF;
          */
        
        
          VAR_EMP_COUNT  := 0;
          VAR_FAIL_COUNT := 0;
          FOR EMP_ROW IN CUR_EMP_SUPERVISOR(IN_SUPERVISORID,
                                            DATE_ROW.AR_DATE_STR) LOOP
            IF GET_DAILY_STATUS(DATE_ROW.AR_DATE_STR,
                                IN_CPNY_ID,
                                EMP_ROW.PERSON_ID) = 1 THEN
              -- 验证该天日考勤是否已经锁定
              VAR_FAIL_COUNT := VAR_FAIL_COUNT + 1;
            ELSE
              BEGIN
              
                AR_DETAIL_CALCULATE_P(EMP_ROW.PERSON_ID, DATE_ROW.AR_DATE_STR, VAR_OUTSTR);
                --AR_RECORD_READ_HTSV(EMP_ROW.PERSON_ID, DATE_ROW.AR_DATE_STR, 'HTSV', VAR_OUTSTR);
                DBMS_OUTPUT.PUT_LINE('calculation completed, use ' ||
                                     TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 +
                                           0.005,
                                           2) || ' sec. ');
              EXCEPTION
                WHEN OTHERS THEN
                  -- 自定义可以传达到客户端的专有错误
                  RAISE_APPLICATION_ERROR(-20101,
                                          'employee [' || EMP_ROW.LOCAL_NAME ||
                                          EMP_ROW.PERSON_ID || '] calculation has false',
                                          TRUE);
              END;
            END IF;
            VAR_EMP_COUNT := VAR_EMP_COUNT + 1;
          END LOOP;
          VAR_DATE_COUNT := VAR_DATE_COUNT + 1;
        
        EXCEPTION
          WHEN NO_PERMIT -- 如果当天考勤已经锁定不做任何处理
           THEN
            VAR_FAIL_COUNT := VAR_FAIL_COUNT + 1;
        END;
      END LOOP;
      ---     DBMS_OUTPUT.PUT_LINE('计算追溯加班休假，班次改变后计算 ');
      ---计算追溯加班休假
      /*  AR_DETAIL_LASTMONTH_PROC(IN_CPNY_ID,INOUT_EMPID) ;*/
    
      ---班次改变后计算
      --AR_DETAIL_CHANGESHIFT_PROC(IN_CPNY_ID, INOUT_EMPID);
      ----     DBMS_OUTPUT.PUT_LINE('计算追溯加班休假，班次改变后计算 完成用时 '||TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||  ' 秒. ');
    
      INOUT_EMPID := TO_CHAR(VAR_EMP_COUNT) || ' employee ' ||
                     TO_CHAR(VAR_DATE_COUNT) || ' day attendance calculation completed, use ' ||
                     TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                     ' sec. ';
      IF VAR_FAIL_COUNT <> 0 THEN
        INOUT_EMPID := INOUT_EMPID || '<font color="Red">Because day attendance was lock，' ||
                       TO_CHAR(VAR_FAIL_COUNT) || 'employee/day attendance cannot caculation.</font>';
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
          VAR_EMP_COUNT  := 0;
          VAR_FAIL_COUNT := 0;
          IF IN_SONDEPTYN = 'YES' THEN
            ---------------进行部门明细计算，包含该部门的子部门-----------------
          
            FOR EMP_ROW IN CUR_EMP_DEPT_SONS(IN_DEPTNO,
                                             DATE_ROW.AR_DATE_STR) LOOP
            
              --- DBMS_OUTPUT.PUT_LINE( EMP_ROW.PERSON_ID);
            
              IF GET_DAILY_STATUS(DATE_ROW.AR_DATE_STR,
                                  IN_CPNY_ID,
                                  EMP_ROW.PERSON_ID) = 1 THEN
                -- 验证该天日考勤是否已经锁定
                VAR_FAIL_COUNT := VAR_FAIL_COUNT + 1;
              ELSE
                BEGIN
                  --  DBMS_OUTPUT.PUT_LINE(GET_AR_EMPSHIFT_DAYNIGHT( EMP_ROW.PERSON_ID, DATE_ROW.AR_DATE_STR,IN_CPNY_ID) );
                  --分夜班后者白班计算 或者所有
                  IF IN_TYPE = 'ALL' 
                   THEN
                  
                    AR_DETAIL_CALCULATE_P(EMP_ROW.PERSON_ID, DATE_ROW.AR_DATE_STR, VAR_OUTSTR);
                    --AR_RECORD_READ_HTSV(EMP_ROW.PERSON_ID, DATE_ROW.AR_DATE_STR, 'HTSV', VAR_OUTSTR);
                    --   DBMS_OUTPUT.PUT_LINE('部门明细计算，包含该部门的子部门完成用时 '||TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||  ' 秒. ');
                  END IF;
                EXCEPTION
                
                  WHEN OTHERS THEN
                    RAISE_APPLICATION_ERROR(-20101,
                                            'employee [' || EMP_ROW.LOCAL_NAME ||
                                            '] calculation has false',
                                            TRUE);
                END;
              END IF;
              VAR_EMP_COUNT := VAR_EMP_COUNT + 1;
            END LOOP;
          
          ELSE
            ---------------进行部门明细计算，不包含该部门的子部门-----------------
            FOR EMP_ROW IN CUR_EMP_DEPT(IN_DEPTNO, DATE_ROW.AR_DATE_STR) LOOP
              IF GET_DAILY_STATUS(DATE_ROW.AR_DATE_STR,
                                  IN_CPNY_ID,
                                  EMP_ROW.PERSON_ID) = 1 THEN
                -- 验证该天日考勤是否已经锁定
                VAR_FAIL_COUNT := VAR_FAIL_COUNT + 1;
              ELSE
                BEGIN
                
                  AR_DETAIL_CALCULATE_P(EMP_ROW.PERSON_ID, DATE_ROW.AR_DATE_STR, VAR_OUTSTR);
                  --AR_RECORD_READ_HTSV(EMP_ROW.PERSON_ID, DATE_ROW.AR_DATE_STR, 'HTSV', VAR_OUTSTR);
                
                  --   DBMS_OUTPUT.PUT_LINE('部门明细计算，不包含该部门的子部门完成用时 '||TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||  ' 秒. ');
                EXCEPTION
                
                  WHEN OTHERS THEN
                    RAISE_APPLICATION_ERROR(-20101,
                                            'employee [' || EMP_ROW.LOCAL_NAME ||
                                            '] calculation has false',
                                            TRUE);
                END;
              END IF;
              VAR_EMP_COUNT := VAR_EMP_COUNT + 1;
            END LOOP;
          END IF;
        
          VAR_DATE_COUNT := VAR_DATE_COUNT + 1;
        END;
      END LOOP;
    
      ---    DBMS_OUTPUT.PUT_LINE('计算追溯加班休假，班次改变后计算 ');
      ---计算追溯加班休假
      --AR_DETAIL_LASTMONTH_PROC(IN_CPNY_ID,INOUT_EMPID) ;
    
      ---班次改变后计算
      AR_DETAIL_CHANGESHIFT_PROC(IN_CPNY_ID, INOUT_EMPID);
      ---   DBMS_OUTPUT.PUT_LINE('计算追溯加班休假，班次改变后计算 完成用时 '||TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||  ' 秒. ');
    
      INOUT_EMPID := TO_CHAR(VAR_EMP_COUNT) || ' employee ' ||
                     TO_CHAR(VAR_DATE_COUNT) || ' day attendance calculation completed, use ' ||
                     TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                     ' sec. ';
      IF VAR_FAIL_COUNT <> 0 THEN
        INOUT_EMPID := INOUT_EMPID || '<font color="Red">Because day attendance was lock，' ||
                       TO_CHAR(VAR_FAIL_COUNT) || 'employee/day attendance cannot caculation.</font>';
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
          -- DBMS_OUTPUT.PUT_LINE( GET_DAILY_STATUS(DATE_ROW.AR_DATE_STR, IN_CPNY_ID, INOUT_EMPID));
          IF GET_DAILY_STATUS(DATE_ROW.AR_DATE_STR, IN_CPNY_ID, INOUT_EMPID) = 1 THEN
            -- 验证该天月考勤是否已经锁定
            VAR_FAIL_COUNT := VAR_FAIL_COUNT + 1;
          
          ELSE
            BEGIN
              IF IN_TYPE = 'ALL' THEN
                SELECT EMPID
                  INTO VAR_EMP_ID
                  FROM HR_EMPLOYEE
                 WHERE PERSON_ID = INOUT_EMPID
                   AND ROWNUM = 1;
              END IF;
            
              AR_DETAIL_CALCULATE_P(INOUT_EMPID, DATE_ROW.AR_DATE_STR, VAR_OUTSTR);
              --AR_RECORD_READ_HTSV(INOUT_EMPID, DATE_ROW.AR_DATE_STR, 'HTSV', VAR_OUTSTR);
            
              ---  DBMS_OUTPUT.PUT_LINE('员工别日考勤明晰计算 完成用时 '||TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||  ' 秒. ');
            
            EXCEPTION
              WHEN OTHERS THEN
                RAISE_APPLICATION_ERROR(-20101, 'employee caculation have problem', TRUE);
            END;
          END IF;
          VAR_DATE_COUNT := VAR_DATE_COUNT + 1;
        EXCEPTION
          WHEN NO_PERMIT -- 如果当天考勤已经锁定不做任何处理
           THEN
            VAR_FAIL_COUNT := VAR_FAIL_COUNT + 1;
        END;
      END LOOP;
      ---     DBMS_OUTPUT.PUT_LINE('计算追溯加班休假，班次改变后计算 ');
    
      ---计算追溯加班休假
      --AR_DETAIL_LASTMONTH_PROC(IN_CPNY_ID,INOUT_EMPID) ;
    
      ---班次改变后计算
      AR_DETAIL_CHANGESHIFT_PROC(IN_CPNY_ID, INOUT_EMPID);
      ----DBMS_OUTPUT.PUT_LINE('计算追溯加班休假，班次改变后计算 完成用时 '||TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||  ' 秒. ');
    
      INOUT_EMPID := TO_CHAR(VAR_DATE_COUNT) || ' day attendance calculation completed, use ' ||
                     TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                     ' sec. ';
      IF VAR_FAIL_COUNT <> 0 THEN
        INOUT_EMPID := INOUT_EMPID || '<font color="Red">Because day attendance was lock，' ||
                       TO_CHAR(VAR_FAIL_COUNT) || 'day attendance cannot caculation.</font>';
      END IF;
  END CASE;
EXCEPTION
  WHEN CASE_NOT_FOUND THEN
    RAISE_APPLICATION_ERROR(-20101, 'Invalid calculation type, calculation failed');
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20101, 'Unspecified error', TRUE);
  
    EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

