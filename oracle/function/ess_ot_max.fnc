CREATE OR REPLACE FUNCTION "ESS_OT_MAX" (IN_FLAG         VARCHAR2,--备用字段
                                      IN_PERSON_ID    VARCHAR2,
                                      IN_OT_TYPE_CODE VARCHAR2,
                                      IN_CPNY_ID      VARCHAR2,
                                      IN_LENGTH       VARCHAR2)
  RETURN NUMBER IS

  V_OT_COUNT NUMBER;
  V_OT_MAX   NUMBER;

  /**
    获取时长时 判断是否超过了最大的加班时长；
  BY:WANG QIANG
  **/

BEGIN

  V_OT_MAX := 0;

  ---同一个加班类型可能，最大时长也不一样，参考PN的社外加班，优先取动态组那项，取不到再取默认项
  BEGIN
    SELECT MAX_VALUE
      INTO V_OT_MAX
      FROM ar_item_param m, ar_emp_group p, hr_employee e
     where M.GROUP_NO = P.GROUP_NO
       AND M.MAX_VALUE IS NOT NULL
       AND m.cpny_id = IN_CPNY_ID
       AND M.APPLY_TYPE = IN_OT_TYPE_CODE
       AND P.PERSON_ID = IN_PERSON_ID
       AND e.person_id = p.person_id
       AND ROWNUM = 1;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN

      V_OT_MAX := 0;

  END;

  IF V_OT_MAX = 0 THEN
    BEGIN
      SELECT MAX(M.MAX_VALUE)
        INTO V_OT_MAX
        FROM ar_item_param m
       where m.cpny_id = IN_CPNY_ID
         AND M.APPLY_TYPE = IN_OT_TYPE_CODE;

    EXCEPTION
      WHEN NO_DATA_FOUND THEN

        V_OT_MAX := 0;

    END;
  END IF;
  IF NVL(IN_LENGTH, 0) > V_OT_MAX THEN
    V_OT_COUNT := V_OT_MAX;
  ELSE
    V_OT_COUNT := NVL(IN_LENGTH, 0);
  END IF;
  RETURN V_OT_COUNT;
END;
/

