CREATE OR REPLACE PROCEDURE "HR_REVOKES_DISPATCH" (IN_TRANSNO VARCHAR2) AUTHID CURRENT_USER IS
  VAR_STARTDATE  DATE;
  VAR_ENDDATE    DATE;
  VAR_TRANS_CODE VARCHAR2(500);
  VAR_PERSON_ID  VARCHAR2(500);
  VAR_CONTENTS   VARCHAR2(500);
  VAR_REMARK     VARCHAR2(500);

  /******************************************************************************
     NAME    :    -- HR_REVOKES_DISPATCH
     PURPOSE :    -- 根据发令编号对发令进行撤销功能
     IMPUT   :    -- IN_TRANSNO
     OUTPUT  :    -- inout_empid 计算时间和人数,或者计算失败原因
     Author  :    -- system
     CreateDate : -- 2014-07-26 11:38:08
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

  ******************************************************************************/

BEGIN
  BEGIN
    SELECT TO_DATE(T.START_DATE, 'YYYYMM'), --根据发令的编号找到此发令的相关信息
           TO_DATE(T.END_DATE, 'YYYYMM'),
           T.TRANS_CODE,
           T.PERSON_ID,
           T.CONTENTS,
           T.REMARK
      INTO VAR_STARTDATE,
           VAR_ENDDATE,
           VAR_TRANS_CODE,
           VAR_PERSON_ID,
           VAR_CONTENTS,
           VAR_REMARK
      FROM HR_DISPATCH T
     WHERE T.TRANS_NO = IN_TRANSNO
       AND ROWNUM = 1;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_STARTDATE := TO_DATE(NULL);
      VAR_ENDDATE   := TO_DATE(NULL);
  END;

  IF VAR_ENDDATE IS NOT NULL AND VAR_ENDDATE > SYSDATE THEN
    --判断发令的结束日期不为空并且发令的结束日期大于当前日期
    --更新原有发令的结束日期和状态
    UPDATE HR_DISPATCH T
       SET T.END_DATE = TO_CHAR(SYSDATE, 'YYYYMM'),
           T.ACTIVITY = 1,
           T.STATE    = 2
     WHERE T.TRANS_NO = IN_TRANSNO;
    --新插入一条将要撤销的发令
    INSERT INTO HR_DISPATCH
      (EXP_INSIDE_NO,
       TRANS_NO,
       TRANS_CODE,
       PERSON_ID,
       CONTENTS,
       START_DATE,
       END_DATE,
       CREATE_DATE,
       UPDATE_DATE,
       ACTIVITY,
       STATE,
       REMARK,
       ORDER_DATE)
    VALUES
      (HR_TRANS_NO_SEQ.Nextval,
       IN_TRANSNO,
       VAR_TRANS_CODE,
       VAR_PERSON_ID,
       VAR_CONTENTS,
       TO_CHAR(ADD_MONTHS(SYSDATE, 1), 'YYYYMM'),
       TO_CHAR(VAR_ENDDATE, 'YYYYMM'),
       SYSDATE,
       SYSDATE,
       2,
       2,
       VAR_REMARK,
       SYSDATE);
  END IF;
  COMMIT;
END;
/

