CREATE OR REPLACE FUNCTION "GET_PA_POSITTION_SUB_LM_F" ( IN_PERSONID VARCHAR2,
                                                                                        IN_PROB_PROP NUMBER,
                                                                                        IN_AR_START_DATE VARCHAR2,
                                                                                        IN_AR_END_DATE VARCHAR2)
  RETURN NUMBER IS
  VAR_FEE           NUMBER := 0; --职责津贴
  VAR_COUNT         NUMBER ;--计数
  VAR_S_DATE         VARCHAR2(10) ;--任职开始日期
  VAR_MONTH         VARCHAR2(6) ;--任职开始月
  VAR_POSITION_NO         VARCHAR2(20) ;--职责No
  VAR_DAYS         NUMBER :=0 ;--任职天数

  /******************************************************************************
     NAME:       GET_PA_POSITTION_SUB_LM_F
     PURPOSE:    职责津贴补发计算   IN_PA_SCHEDULE_NO,IN_PERSONID
                      上月10日后入职并且没有发工资的 本月需要补发上月的职责津贴
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015/10/28   Esprince       1. Created this procedure.

  ******************************************************************************/
BEGIN
  --检查上月月员工是否有职责
  SELECT COUNT(HEI.PERSON_ID)INTO VAR_COUNT
      FROM HR_EXPERIENCE_INSIDE HEI
      WHERE HEI.PERSON_ID = IN_PERSONID AND HEI.POSITION_NO IS NOT NULL
      AND TO_CHAR(HEI.START_DATE,'YYYY/MM/DD') BETWEEN IN_AR_START_DATE AND IN_AR_END_DATE ;

  IF VAR_COUNT > 0 THEN
    BEGIN
      --获取任职开始日期和职责
      SELECT TO_CHAR(MAX(HEI.START_DATE),'YYYY/MM/DD'),TO_CHAR(MAX(HEI.START_DATE),'YYYYMM'),HEI.POSITION_NO
      INTO VAR_S_DATE,VAR_MONTH,VAR_POSITION_NO
      FROM HR_EXPERIENCE_INSIDE HEI
        WHERE HEI.PERSON_ID = IN_PERSONID AND HEI.POSITION_NO IS NOT NULL
        AND TO_CHAR(HEI.START_DATE,'YYYY/MM/DD') BETWEEN IN_AR_START_DATE AND IN_AR_END_DATE ;
        
        --计算任职天数
        SELECT GET_AR_SHOULDWORK_DAYS(VAR_S_DATE,IN_AR_END_DATE,'TSTO',IN_PERSONID)
        INTO VAR_DAYS
        FROM DUAL;
        
        --计算出职责津贴
        SELECT SUM(PPDO.RETURN_VALUE)/21.75*VAR_DAYS*IN_PROB_PROP
        INTO VAR_FEE
        FROM PA_PARAM_DATA_OTHER PPDO
        WHERE PPDO.PARAM_NO = 3 AND PPDO.FIELD1_VALUE = VAR_POSITION_NO
        AND VAR_MONTH BETWEEN PPDO.START_MONTH AND PPDO.END_MONTH
        AND PPDO.ACTIVITY = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
          VAR_FEE := 0;
        WHEN OTHERS THEN
          VAR_FEE := 0;
      END;
  END IF;

  RETURN VAR_FEE;
END GET_PA_POSITTION_SUB_LM_F;
/

