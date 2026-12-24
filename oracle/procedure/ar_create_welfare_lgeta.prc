CREATE OR REPLACE PROCEDURE "AR_CREATE_WELFARE_LGETA" (IN_YEAR   VARCHAR2,
                                                      IN_DATE VARCHAR2) IS
  V_NUMBER NUMBER := 0;
  V_LEAVE  NUMBER := 0;
  --V_activity NUMBER := 0;
  VAR_CPNY VARCHAR(20) := 'LGETA';

  V_TEN_S NUMBER := 0;
  V_TEN_E NUMBER := 0;

  V_COMPANY     NUMBER := 6; -- 公司
  V_STATUTORY   NUMBER := 0; -- 法定
  V_WELFARE     NUMBER := 0; -- 福利
  V_ZONGTIANSHU NUMBER := 0; -- 总天数

  CURSOR CUR_EMP IS
    SELECT A.PERSON_ID,
           A.DATE_STARTED,
           A.DATE_LEFT,
           TO_CHAR(A.DATE_STARTED, 'YYYY') STARTYEAR,
           TO_CHAR(A.DATE_LEFT, 'YYYY') LEFTYEAR,
           A.STATUS_CODE,
           A.EMP_TYPE_CODE,
           A.YY_VAC_STD_DATE, -- 年假基准
           TO_CHAR(A.YY_VAC_STD_DATE, 'YYYY') YY_VAC_STD_DATEYEAR,
           TRUNC(MONTHS_BETWEEN(SYSDATE, A.YY_VAC_STD_DATE), 1) AS INNER_WORK_MONTH,
           TRUNC(MONTHS_BETWEEN(SYSDATE, A.DATE_STARTED), 1) AS INNER_MONTH
      FROM HR_EMPLOYEE A
     WHERE A.CPNY_ID = VAR_CPNY
       AND A.DATE_LEFT IS NULL;


BEGIN

  DECLARE
    CUR_EMP_ROW CUR_EMP%ROWTYPE;
  BEGIN

    OPEN CUR_EMP;

    LOOP
      FETCH CUR_EMP
        INTO CUR_EMP_ROW;
      EXIT WHEN CUR_EMP%NOTFOUND;

      BEGIN
           IF   TRUNC(MONTHS_BETWEEN(TO_DATE(IN_DATE,'YYYY/MM/DD'),CUR_EMP_ROW.DATE_STARTED), 1)  >= 12 THEN
             V_WELFARE := 4;

           END IF;
        /**
          插入数据
        **/
        SELECT COUNT(*)
          INTO V_NUMBER
          FROM AR_VAC_EMP
         WHERE AR_VAC_EMP.PERSON_ID = CUR_EMP_ROW.PERSON_ID
           AND AR_VAC_EMP.VAC_ID = IN_YEAR
           AND AR_VAC_EMP.CPNY_ID = VAR_CPNY
           AND AR_VAC_EMP.VAC_TP = '2648'; --福利


         IF V_NUMBER > 0 THEN
            UPDATE AR_VAC_EMP
               SET AR_VAC_EMP.TOT_VAC_CNT = V_WELFARE,
                      AR_VAC_EMP.UPDATE_DATE = SYSDATE
             WHERE AR_VAC_EMP.VAC_ID = IN_YEAR
               AND AR_VAC_EMP.PERSON_ID = CUR_EMP_ROW.PERSON_ID
               AND AR_VAC_EMP.CPNY_ID = VAR_CPNY
               AND AR_VAC_EMP.VAC_TP = '2648'; --福利
        ELSE
          --插入 福利年假
            INSERT INTO AR_VAC_EMP
              (VACATION_NO,
               TOT_VAC_CNT,
               PERSON_ID,
               VAC_TP,
               VAC_ID,
               CPNY_ID,
               CREATE_DATE,
               ACTIVITY,
               LEAVE_TOTAL)
            VALUES
              (AR_VACATION_SEQ.NEXTVAL,
               V_WELFARE,
               CUR_EMP_ROW.PERSON_ID,
               '2648',
               IN_YEAR,
               VAR_CPNY,
               SYSDATE,
               0,
               NVL(V_LEAVE, 0));

        END IF;

      END;

    END LOOP;

    CLOSE CUR_EMP;
  EXCEPTION
    WHEN OTHERS THEN
      IF CUR_EMP%ISOPEN THEN
        CLOSE CUR_EMP;
      END IF;

  END;

  COMMIT;
END AR_CREATE_WELFARE_LGETA;
/

