CREATE OR REPLACE PROCEDURE AR_SHIFTGROUP_CHANGE_P (IN_PERSON_ID    VARCHAR2,
                                                IN_BEFOR_SHIFT_NO   VARCHAR2, --更改之前的SHIFT_NO
                                                IN_SHIFT_NO         VARCHAR2, --更改之后的SHIFT_NO
                                                IN_START_DATE       VARCHAR2, --开始日期
                                                IN_REMARK           VARCHAR2, --备注
                                                IN_CREATED_BY       VARCHAR2,
                                                IN_CREATED_IP       VARCHAR2) IS
  /******************************************************************************
     NAME:       AR_SHIFTGROUP_CHANGE_P
     PURPOSE:    班组变更，同时改变HR_EMPLOYEE的SHIFT_NO,并且重置AR_DETAIL

     REVISIONS:
     VER        DATE        AUTHOR           DESCRIPTION
     ---------  ----------  ---------------  ------------------------------------
     1.0        30/09/2015   ESPRINCE       1. CREATED THIS PROCEDURE.

  ******************************************************************************/
  V_TEMP VARCHAR2(200);
  V_CHANGE_START_DATE DATE;
BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  --插入新的班组记录
  INSERT INTO AR_SHIFTGROUP_MANAGEMENT
                (AR_SHIFTGROUP_MANAGE_NO,
                 PERSON_ID,
                 BEFOR_SHIFT_NO,
                 SHIFT_NO,
                 START_DATE,
                 REMARK,
                 CREATE_DATE,
                 CREATED_BY,
                 CREATED_IP,
                 ACTIVITY)
                 VALUES(
                     AR_SHIFTGROUP_MANAGEMENT_SEQ.NEXTVAL,
                     IN_PERSON_ID,
                     IN_BEFOR_SHIFT_NO,
                     IN_SHIFT_NO,
                     TO_DATE(IN_START_DATE,'YYYY-MM-DD'),
                     IN_REMARK,
                     SYSDATE,
                     IN_CREATED_BY,
                     IN_CREATED_IP,
                     1
                 );
                 
  IF IN_START_DATE <= TO_CHAR(SYSDATE,'YYYY-MM-DD') THEN
    
      --更新员工信息表
      UPDATE HR_EMPLOYEE SET
            SHIFT_NO = IN_SHIFT_NO
          WHERE PERSON_ID = IN_PERSON_ID;
      
  END IF;
  --更新员工历史信息表    
      UPDATE HR_EMP_HISTORY_STATUS
               SET SHIFT_GROUP = IN_SHIFT_NO
             WHERE PERSON_ID = IN_PERSON_ID
               AND DATE_STR >= replace(replace(IN_START_DATE,'-','/'),'.','/');

  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';

END;
/

