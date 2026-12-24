CREATE OR REPLACE FUNCTION "AR_GET_YEZHUANBAI" (in_person_id   VARCHAR2,
                                               in_ar_date_str VARCHAR2,
                                               in_cpny_id     VARCHAR2)
  RETURN VARCHAR2 IS
  VAR_YSEORNO        VARCHAR2(20);
  V_NIGHT_WORK_LAST  VARCHAR2(20);
  V_NIGHT_WORK_NEXT  VARCHAR2(20);
  V_NIGHT_WORK_TODAY VARCHAR2(20);
  /******************************************************************************
     NAME    :    -- GET_AR_SHIFTNO
     PURPOSE :    -- 得到此员工的班次号
     IMPUT   :    -- in_in_person_id 员工号, in_ar_date_str 日期,  in_cpny_id 公司ID
     OUTPUT  :    -- none
     Author  :    -- system
     CreateDate : -- 2011-12-29 16:07:52
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

  ******************************************************************************/
BEGIN
  --取得昨天是否是夜班
  SELECT DECODE(COUNT(*), 1, 'Y', 'N')
    INTO V_NIGHT_WORK_LAST
    FROM AR_SHIFT020 S
   WHERE TO_CHAR(S.TO_TIME, 'HH24') < TO_CHAR(S.FROM_TIME, 'HH24')
     AND S.SHIFT_NO =
         GET_AR_SHIFTNO(in_person_id,
                        TO_CHAR(TO_DATE(in_ar_date_str, 'YYYY/MM/DD') - 1,
                                'YYYY/MM/DD'),
                        in_cpny_id)
     AND ROWNUM = 1;

  --取得明天是否是夜班
  SELECT DECODE(COUNT(*), 1, 'Y', 'N')
    INTO V_NIGHT_WORK_NEXT
    FROM AR_SHIFT020 S
   WHERE TO_CHAR(S.TO_TIME, 'HH24') < TO_CHAR(S.FROM_TIME, 'HH24')
     AND S.SHIFT_NO =
         GET_AR_SHIFTNO(in_person_id,
                        TO_CHAR(TO_DATE(in_ar_date_str, 'YYYY/MM/DD') + 1,
                                'YYYY/MM/DD'),
                        in_cpny_id);
  --取得今天是否是夜班
  SELECT DECODE(COUNT(*), 1, 'Y', 'N')
    INTO V_NIGHT_WORK_TODAY
    FROM AR_SHIFT020 S
   WHERE TO_CHAR(S.TO_TIME, 'HH24') < TO_CHAR(S.FROM_TIME, 'HH24')
     AND S.SHIFT_NO =
         GET_AR_SHIFTNO(in_person_id,
                        TO_CHAR(TO_DATE(in_ar_date_str, 'YYYY/MM/DD'),
                                'YYYY/MM/DD'),
                        in_cpny_id)
     AND ROWNUM = 1;

  IF V_NIGHT_WORK_TODAY = 'Y' THEN
    IF V_NIGHT_WORK_NEXT = 'Y' THEN
      VAR_YSEORNO := 'N';
    ELSIF V_NIGHT_WORK_NEXT = 'N' THEN
      VAR_YSEORNO := 'Y';
    END IF;
  ELSIF V_NIGHT_WORK_TODAY = 'N' THEN
    IF V_NIGHT_WORK_LAST = 'Y' THEN
      VAR_YSEORNO := 'Y';
    ELSIF V_NIGHT_WORK_LAST = 'N' THEN
      VAR_YSEORNO := 'N';
    END IF;
  END IF;

  RETURN VAR_YSEORNO;
END;
/

