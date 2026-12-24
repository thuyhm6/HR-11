CREATE OR REPLACE PROCEDURE "AR_ADD_SCHEDULE_P"(IN_SHIFT_TYPE    VARCHAR2, --排班类型('EMPLOYEE'/'GROUP'/'DEPARTMENT')
                                                IN_SHIFT_ID      VARCHAR2, --员工号/组号/部门号
                                                IN_BEGIN_DATE    VARCHAR2, --开始日期
                                                IN_END_DATE      VARCHAR2, --结束日期
                                                IN_SHIFT_NO      VARCHAR2, --班次序列
                                                IN_SUPERVISOR_ID VARCHAR2, --考勤员工号
                                                IN_CPNY_ID       VARCHAR2,
                                                IN_CREATED_IP    VARCHAR2) IS
  ---IN_TEST 这个参数没用，代码调用的时候多传了一个参数，重启系统不方面，就先加了一个参数
  I INT;
  --var_empids       VARCHAR2 (500);                                       --取得员工号序列的SQL语句
  VAR_SHIFT_LEFT VARCHAR2(500); --剩余班次序列
  VAR_SHIFT_NO   INT;
  VAR_TYPE_ID    NUMBER := 0;
  --当前班次号
  /******************************************************************************
     NAME:       AR_MAKE_SCHEDULE
     PURPOSE:    按员工号/动态组/部门号生成人员的班次,存入 AR_SCHEDULE 表中
  
     REVISIONS:
     VER        DATE        AUTHOR           DESCRIPTION
     ---------  ----------  ---------------  ------------------------------------
     1.0        03/03/2006   PENNIX       1. CREATED THIS PROCEDURE.
  
     NOTES:
  
     AUTOMATICALLY AVAILABLE AUTO REPLACE KEYWORDS:
        OBJECT NAME:     AR_MAKE_SCHEDULE
        SYSDATE:         03/03/2006
        DATE AND TIME:   03/03/2006, 19:35:47, AND 03/03/2006 19:35:47
        USERNAME:        PENNIX (SET IN TOAD OPTIONS, PROCEDURE EDITOR)
        TABLE NAME:       (SET IN THE "New PL/SQL Object" DIALOG)
  
  ******************************************************************************/
BEGIN
  VAR_SHIFT_LEFT := IN_SHIFT_NO;

  DECLARE
    CURSOR CUR_DATE IS
      SELECT DDATE, NVL(STATUTORY_FLAG, 0) STATUTORY_FLAG, DDATE_STR
        FROM AR_CALENDER
       WHERE DDATE_STR >= REPLACE(IN_BEGIN_DATE, '-', '/')
         AND DDATE_STR <= REPLACE(IN_END_DATE, '-', '/')
         AND CPNY_ID = IN_CPNY_ID
       ORDER BY AR_CALENDER.DDATE;
  
    DATE_CUR CUR_DATE%ROWTYPE;
  BEGIN
    OPEN CUR_DATE;
  
    LOOP
      FETCH CUR_DATE
        INTO DATE_CUR;
    
      EXIT WHEN CUR_DATE%NOTFOUND;
    
      IF INSTR(VAR_SHIFT_LEFT, '-') > 0 --包含两个以上班次
       THEN
        VAR_SHIFT_NO   := TO_NUMBER(SUBSTR(VAR_SHIFT_LEFT,
                                           1,
                                           INSTR(VAR_SHIFT_LEFT, '-') - 1)); --取得当前班次
        VAR_SHIFT_LEFT := SUBSTR(VAR_SHIFT_LEFT,
                                 INSTR(VAR_SHIFT_LEFT, '-') + 1, --取得剩余班次
                                 LENGTH(VAR_SHIFT_LEFT));
      ELSE
        -- 只有一个班次
        VAR_SHIFT_NO := TO_NUMBER(VAR_SHIFT_LEFT);
      
        IF INSTR(IN_SHIFT_NO, '-') > 0 -- 如果到最后一个班次，并且班次列表包含两个以上班次，从新遍例班次列表
         THEN
          VAR_SHIFT_LEFT := IN_SHIFT_NO;
        END IF;
      END IF;
    
      CASE UPPER(IN_SHIFT_TYPE) --根据不同的类型处理不同的排班逻辑
        WHEN 'EMPLOYEE' THEN
          --按员工工号排班
          EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM AR_SCHEDULE_' ||
                            IN_CPNY_ID ||
                            ' WHERE PERSON_ID = :PERSON_ID AND TO_DATE(AR_DATE_STR,''YYYY-MM-DD'') = :AR_DATE_STR AND LOCK_YN = ''Y'' '
            INTO I
            USING IN_SHIFT_ID, DATE_CUR.DDATE;
          IF I = 0 -- 判断循环的当前日期是否已经存在排班数据
           THEN
            EXECUTE IMMEDIATE 'DELETE FROM AR_SCHEDULE_' || IN_CPNY_ID ||
                              ' WHERE PERSON_ID = :PERSON_ID ' ||
                              ' AND TO_DATE(AR_DATE_STR,''YYYY-MM-DD'') = :AR_DATE_STR AND LOCK_YN <> ''Y'''
              USING IN_SHIFT_ID, DATE_CUR.DDATE;
          
            EXECUTE IMMEDIATE 'INSERT INTO AR_SCHEDULE_' || IN_CPNY_ID ||
                              ' (PK_NO, PERSON_ID, SHIFT_NO, AR_DATE_STR, LOCK_YN, CREATE_DATE, CREATED_BY)' ||
                              'VALUES(AR_SCHEDULE_SEQ.NEXTVAL,:PERSON_ID,:SHIFT_NO,:AR_DATE_STR, ''N'', SYSDATE, :CREATED_BY)'
              USING IN_SHIFT_ID, VAR_SHIFT_NO, TO_CHAR(DATE_CUR.DDATE, 'YYYY/MM/DD'), IN_SUPERVISOR_ID;
          
          END IF;
        WHEN 'GROUP' THEN
          --按动态组排班
          -- 删除登陆者有管理权限的人员的当前日期的排班信息
          EXECUTE IMMEDIATE 'DELETE FROM AR_SCHEDULE_' || IN_CPNY_ID ||
                            '  WHERE PERSON_ID IN ' ||
                            '        (SELECT AR_EMP_GROUP.PERSON_ID ' ||
                            '           FROM AR_EMP_GROUP, HR_EMPLOYEE, AR_SUPERVISOR_INFO ' ||
                            '          WHERE GROUP_NO = :GROUP_NO ' ||
                            '            AND AR_EMP_GROUP.PERSON_ID = HR_EMPLOYEE.PERSON_ID ' ||
                            '            AND HR_EMPLOYEE.DEPTNO = AR_SUPERVISOR_INFO.DEPTNO ' ||
                            '            AND AR_SUPERVISOR_INFO.PERSON_ID = :PERSON_ID) ' ||
                            '    AND TO_DATE(AR_DATE_STR,''YYYY-MM-DD'') = :AR_DATE_STR ' ||
                            '    AND LOCK_YN <> ''Y'' '
            USING IN_SHIFT_ID, IN_SUPERVISOR_ID, DATE_CUR.DDATE;
        
          EXECUTE IMMEDIATE 'INSERT INTO AR_SCHEDULE_' || IN_CPNY_ID ||
                            '  (PK_NO, PERSON_ID, SHIFT_NO, AR_DATE_STR, LOCK_YN, CREATE_DATE, CREATED_BY) ' ||
                            '  SELECT AR_SCHEDULE_SEQ.NEXTVAL,AR_EMP_GROUP.PERSON_ID, ' ||
                            '        :SHIFT_NO, :AR_DATE_STR1, ''N'', SYSDATE, :CREATED_BY ' ||
                            '    FROM AR_EMP_GROUP, HR_EMPLOYEE ' ||
                            '   WHERE AR_EMP_GROUP.PERSON_ID = HR_EMPLOYEE.PERSON_ID ' ||
                            '     AND (HR_EMPLOYEE.DATE_LEFT > :DDATE ' || -- 判断退社
                            '         OR HR_EMPLOYEE.DATE_LEFT IS NULL) ' ||
                            '     AND GROUP_NO = :GROUP_NO AND AR_EMP_GROUP.PERSON_ID NOT IN( ' ||
                            '      SELECT PERSON_ID FROM AR_SCHEDULE_' ||
                            IN_CPNY_ID || -- 过滤掉没有被删除的排班信息
                            '           WHERE TO_DATE(AR_DATE_STR,''YYYY-MM-DD'') = :AR_DATE_STR2 ) '
            USING var_shift_no, TO_CHAR(DATE_CUR.DDATE, 'YYYY/MM/DD'), IN_SUPERVISOR_ID, DATE_CUR.DDATE, in_shift_id, DATE_CUR.DDATE;
        
        WHEN 'DEPARTMENT' THEN
          --按部门排班，不包含子部门
          EXECUTE IMMEDIATE ' DELETE FROM AR_SCHEDULE_' || IN_CPNY_ID ||
                            ' WHERE PERSON_ID IN ( ' ||
                            ' SELECT PERSON_ID FROM HR_EMPLOYEE WHERE DEPTNO = :DEPTNO ) ' ||
                            '   AND TO_DATE(AR_DATE_STR,''YYYY-MM-DD'') = :AR_DATE_STR AND LOCK_YN <> ''Y'' '
            USING in_shift_id, DATE_CUR.DDATE;
        
          EXECUTE IMMEDIATE 'INSERT INTO AR_SCHEDULE_' || IN_CPNY_ID ||
                            ' (PK_NO, PERSON_ID, SHIFT_NO, AR_DATE_STR, LOCK_YN, CREATE_DATE, CREATED_BY) ' ||
                            '  SELECT AR_SCHEDULE_SEQ.NEXTVAL,PERSON_ID,:SHIFT_NO,:AR_DATE_STR,''N'',SYSDATE,:CREATED_BY ' ||
                            '    FROM HR_EMPLOYEE WHERE DEPTNO = :DEPTNO AND PERSON_ID NOT IN ' ||
                            '         (SELECT PERSON_ID FROM AR_SCHEDULE_' ||
                            IN_CPNY_ID ||
                            ' WHERE TO_DATE(AR_DATE_STR,''YYYY-MM-DD'') = :AR_DATE_STR2) '
            USING var_shift_no, TO_CHAR(DATE_CUR.DDATE, 'YYYY/MM/DD'), IN_SUPERVISOR_ID, in_shift_id, DATE_CUR.DDATE;
        
        WHEN 'DEPARTMENTES' THEN
          --按部门排班，包含子部门
          EXECUTE IMMEDIATE ' DELETE FROM AR_SCHEDULE_' || IN_CPNY_ID ||
                            ' WHERE PERSON_ID IN ( ' ||
                            ' SELECT PERSON_ID FROM HR_EMPLOYEE WHERE DEPTNO IN(SELECT DEPTNO FROM HR_DEPARTMENT ' ||
                            '  START WITH DEPTNO = :DEPTNO CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO )' || ') ' ||
                            '   AND TO_DATE(AR_DATE_STR,''YYYY-MM-DD'') = :AR_DATE_STR AND LOCK_YN <> ''Y'' '
            USING in_shift_id, DATE_CUR.DDATE;
        
          EXECUTE IMMEDIATE 'INSERT INTO AR_SCHEDULE_' || IN_CPNY_ID ||
                            ' (PK_NO, PERSON_ID, SHIFT_NO, AR_DATE_STR, LOCK_YN, CREATE_DATE, CREATED_BY) ' ||
                            ' SELECT AR_SCHEDULE_SEQ.NEXTVAL,PERSON_ID,:SHIFT_NO,:AR_DATE_STR,''N'',SYSDATE,:CREATED_BY ' ||
                            ' FROM HR_EMPLOYEE WHERE DEPTNO IN(SELECT DEPTNO FROM HR_DEPARTMENT START WITH DEPTNO = :DEPTNO ' ||
                            ' CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO ) AND PERSON_ID NOT IN ' ||
                            ' (SELECT PERSON_ID FROM AR_SCHEDULE_' ||
                            IN_CPNY_ID ||
                            ' WHERE TO_DATE(AR_DATE_STR,''YYYY-MM-DD'') = :AR_DATE_STR2) ' ||
                            '  AND ( DATE_LEFT IS NULL or DATE_LEFT >= :AR_DATE_STR2  ) '
            USING var_shift_no, TO_CHAR(DATE_CUR.DDATE, 'YYYY/MM/DD'), IN_SUPERVISOR_ID, in_shift_id, DATE_CUR.DDATE,  DATE_CUR.DDATE;
        WHEN 'CLASSNUM' THEN
          --按班组排班，修改班组日历
        
          EXECUTE IMMEDIATE ' DELETE FROM AR_CALENDER_GROUP WHERE  GROUP_ID= :IN_SHIFT_ID AND AR_DATE_STR = :AR_DATE_STR '
            USING in_shift_id, DATE_CUR.DDATE_STR;
          IF DATE_CUR.STATUTORY_FLAG = 1 THEN
            --如果循环的当天是设置好的法定节假日，则不按照排班的班次插入，按照公司日历的班次插入
            EXECUTE IMMEDIATE ' INSERT INTO AR_CALENDER_GROUP (DDATE,IYEAR,IMONTH,IDAY,IWEEK,WORKDAYFLAG,TYPEID,OVERTYPEID,TYPEID_DEFAULT,' ||
                              ' GROUP_ID,SHIFT_NO,AR_DATE_STR,CPNY_ID,CREATE_DATE,CREATED_BY,ACTIVITY,ORDERNO,OPERATION_ID,CREATED_IP) ' ||
                              ' SELECT DDATE,IYEAR,IMONTH,IDAY,IWEEK,WORKDAYFLAG,TYPEID,OVERTYPEID,TYPEID_DEFAULT,' ||
                              ' :in_shift_id,SHIFT_NO,DDATE_STR,CPNY_ID,SYSDATE,:IN_SUPERVISOR_ID,ACTIVITY,ORDERNO,OPERATION_ID,:IN_CREATED_IP ' ||
                              ' FROM AR_CALENDER T WHERE  T.DDATE_STR= :AR_DATE_STR AND T.CPNY_ID=:IN_CPNY_ID '
              USING in_shift_id, IN_SUPERVISOR_ID, IN_CREATED_IP, DATE_CUR.DDATE_STR, IN_CPNY_ID;
          ELSE
            --不是修改的法定假日
            --查询出当天对应的日期类型
            SELECT ar_shift010.datatype
              into VAR_TYPE_ID
              from ar_shift010
             where ar_shift010.shift_no = var_shift_no
               and ar_shift010.cpny_id = IN_CPNY_ID;
            EXECUTE IMMEDIATE
            
             ' INSERT INTO AR_CALENDER_GROUP (DDATE,IYEAR,IMONTH,IDAY,IWEEK,WORKDAYFLAG,TYPEID,OVERTYPEID,TYPEID_DEFAULT,' ||
             ' GROUP_ID,SHIFT_NO,AR_DATE_STR,CPNY_ID,CREATE_DATE,CREATED_BY,ACTIVITY,ORDERNO,OPERATION_ID,CREATED_IP) ' ||
             ' SELECT DDATE,IYEAR,IMONTH,IDAY,IWEEK,DECODE(:VAR_TYPE_ID,''1440'',1,0),:VAR_TYPE_ID,OVERTYPEID,TYPEID_DEFAULT,' ||
             ' :in_shift_id,:var_shift_no,DDATE_STR,CPNY_ID,SYSDATE,:IN_SUPERVISOR_ID,ACTIVITY,ORDERNO,OPERATION_ID,:IN_CREATED_IP ' ||
             ' FROM AR_CALENDER T WHERE  T.DDATE_STR= :AR_DATE_STR AND T.CPNY_ID=:IN_CPNY_ID '
              USING VAR_TYPE_ID, VAR_TYPE_ID, in_shift_id, var_shift_no, IN_SUPERVISOR_ID, IN_CREATED_IP, DATE_CUR.DDATE_STR, IN_CPNY_ID;
          END IF;
        
      --直接修改对应的班组日历
      /*EXECUTE IMMEDIATE
                      'INSERT INTO AR_SCHEDULE_' || IN_CPNY_ID || ' (PK_NO, PERSON_ID, SHIFT_NO, AR_DATE_STR, LOCK_YN, CREATE_DATE, CREATED_BY) ' ||
                      '  SELECT AR_SCHEDULE_SEQ.NEXTVAL,PERSON_ID,:SHIFT_NO,:AR_DATE_STR,''N'',SYSDATE,:CREATED_BY ' ||
                      '    FROM HR_EMPLOYEE WHERE DEPTNO = :DEPTNO AND PERSON_ID NOT IN ' ||
                      '         (SELECT PERSON_ID FROM AR_SCHEDULE_' || IN_CPNY_ID || ' WHERE TO_DATE(AR_DATE_STR,''YYYY-MM-DD'') = :AR_DATE_STR2) '
                USING var_shift_no, TO_CHAR(DATE_CUR.DDATE, 'YYYY/MM/DD'), IN_SUPERVISOR_ID, in_shift_id,  DATE_CUR.DDATE;*/
      
      END CASE;
    END LOOP;
  
    CLOSE CUR_DATE;
  END;
END;
/

