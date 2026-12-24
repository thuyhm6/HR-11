CREATE OR REPLACE PROCEDURE "AR_VACATIONEMP_NEXT" (IN_YEAR     VARCHAR,
                                                  NEXT_YEAR   VARCHAR,
                                                  IN_CREATEBY   VARCHAR) IS
 V_COUNT NUMBER := 0;
  CURSOR CUR_EMP IS
  select Ap.TOT_VAC_CNT - AP.LIQUIDATION - AP.NEXT_VAC -
       AR_USE_VACATION(IN_YEAR || '12',
                       ap.person_id,
                       Ap.TOT_VAC_CNT - AP.NEXT_VAC - AP.LIQUIDATION,
                       AP.LAST_YEAR_VAC - AP.LIQUIDATION_LAST,
                       2,'') AS BENNIAN ,
       ap.VACATION_NO,t4.person_id
  from hr_employee t4, hr_department hd, ar_vac_emp ap
 WHERE t4.person_id = ap.person_id
   and t4.deptno = hd.deptno
   and ap.ACTIVITY = 1
   and Ap.TOT_VAC_CNT - AP.LIQUIDATION - AP.NEXT_VAC -
       AR_USE_VACATION(IN_YEAR || '12',
                       ap.person_id,
                       Ap.TOT_VAC_CNT - AP.NEXT_VAC - AP.LIQUIDATION,
                       AP.LAST_YEAR_VAC - AP.LIQUIDATION_LAST,
                       2,'') > 0
   AND EXISTS (SELECT *
          FROM AR_SUPERVISOR_INFO F
         WHERE t4.deptno = F.DEPTNO
           AND F.Person_Id = IN_CREATEBY)
   AND ap.vac_id = IN_YEAR
 ORDER BY t4.empid;

BEGIN


FOR EMP_ROW IN CUR_EMP LOOP
        BEGIN
          SELECT COUNT(*)
    INTO V_COUNT
    FROM ar_vac_emp
   WHERE ar_vac_emp.vac_id = NEXT_YEAR
     AND ar_vac_emp.person_id = EMP_ROW.person_id;
  IF V_COUNT > 0 THEN
    UPDATE ar_vac_emp
       SET ar_vac_emp.Last_Year_Vac = EMP_ROW.bennian
     WHERE ar_vac_emp.Vac_Id = NEXT_YEAR
       AND ar_vac_emp.person_id = EMP_ROW.person_id;
  ELSE
    INSERT INTO ar_vac_emp
      (vacation_no,
       person_id,
       vac_tp,
       vac_id,
       create_date,
       activity,
       last_year_vac,created_by)
    values
      (ar_vacation_seq.nextval,
       EMP_ROW.person_id,
       'VacType22',
       NEXT_YEAR,
       SYSDATE,
       0,
       EMP_ROW.BENNIAN,IN_CREATEBY);
  END IF;
UPDATE ar_vac_emp SET ar_vac_emp.Next_Vac=EMP_ROW.BENNIAN,ar_vac_emp.Update_Date=SYSDATE ,ar_vac_emp.Updated_By=IN_CREATEBY WHERE ar_vac_emp.vacation_no=EMP_ROW.VACATION_NO;
      EXCEPTION
          WHEN OTHERS THEN
            -- 自定？可以？？到客？端的？有？？
            RAISE_APPLICATION_ERROR(-20101,
                                    '？除？？？工考勤？生？常',
                                    TRUE);
        END;
      END LOOP;
 COMMIT;
END AR_VACATIONEMP_NEXT;
/

