CREATE OR REPLACE FUNCTION "GET_EMP_WORKSHIFTNO"(in_person_id   VARCHAR2,
                                                 in_ar_date_str VARCHAR2,
                                                 in_cpny_id     VARCHAR2)
  RETURN NUMBER IS
  var_shiftno      VARCHAR2(30);

  /* 取的员工非休息日的上班的班次 roby */
BEGIN

  SELECT SHIFT_NO
    INTO var_shiftno
    FROM AR_SHIFT010
   WHERE SHIFT_ID = 'SHIFT_1'
     AND CPNY_ID = in_cpny_id
     AND ACTIVITY = 1;

  RETURN var_shiftno;
END;
/

