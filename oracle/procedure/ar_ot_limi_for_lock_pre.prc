CREATE OR REPLACE PROCEDURE AR_OT_LIMI_FOR_LOCK_PRE  IS
  /******************************************************************************
     NAME:       AR_CHANGE_LEAVE_DAYS_P
     PURPOSE:    定时插入加班上限锁定标识
     ---------  ----------  ---------------  ------------------------------------
     1.0        27/11/2015   ESPRINCE       1. CREATED THIS PROCEDURE.

  ******************************************************************************/
BEGIN
  UPDATE ESS_OVERTIME_LIMIT_APPLY OT
          SET OT.LOCK_YN ='Y'
     WHERE OT.AR_MONTH_STR = TO_CHAR(ADD_MONTHS(SYSDATE,1),'YYYYMM');
END;
/

