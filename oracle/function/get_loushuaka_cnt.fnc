CREATE OR REPLACE FUNCTION "GET_LOUSHUAKA_CNT" (IN_PERSON_ID   VARCHAR2,
                                               IN_CPNY_ID     VARCHAR2,
                                               IN_AR_MONTHSTR VARCHAR2)
  RETURN NUMBER IS
  var_result  int := 0; -----------统计考勤月漏刷卡次数
  var_result2 int := 0;
BEGIN

  IF IN_CPNY_ID = 'LGEPN' THEN
    SELECT COUNT(DISTINCT T.R_TIME)
      INTO var_result
      FROM AR_MAC_RECORDS_APPLY T
     WHERE T.AFFIRM_FLAG = '1'
       AND T.BATCH_YN = 'N'
       AND T.CPNY_ID = IN_CPNY_ID
       AND T.PERSON_ID = IN_PERSON_ID
       AND T.RECORD_TYPE = 'E'
       AND TO_DATE(TO_CHAR(T.R_TIME, 'YYYY/MM/DD'), 'YYYY/MM/DD') BETWEEN
           get_Ar_Start_date(IN_AR_MONTHSTR,
                             IN_CPNY_ID,
                             GET_AR_STATNO(IN_PERSON_ID, IN_CPNY_ID)) AND
           get_Ar_End_date(IN_AR_MONTHSTR,
                           IN_CPNY_ID,
                           GET_AR_STATNO(IN_PERSON_ID, IN_CPNY_ID));
    IF var_result IS NULL THEN
      var_result := 0;
    END IF;

  ELSE
    SELECT COUNT(DISTINCT T.R_TIME)
      INTO var_result
      FROM AR_MAC_RECORDS_APPLY T
     WHERE T.AFFIRM_FLAG = '1'
       AND T.BATCH_YN = 'N'
       AND T.CPNY_ID = IN_CPNY_ID
       AND T.PERSON_ID = IN_PERSON_ID
       AND TO_DATE(TO_CHAR(T.R_TIME, 'YYYY/MM/DD'), 'YYYY/MM/DD') BETWEEN
           get_Ar_Start_date(IN_AR_MONTHSTR,
                             IN_CPNY_ID,
                             GET_AR_STATNO(IN_PERSON_ID, IN_CPNY_ID)) AND
           get_Ar_End_date(IN_AR_MONTHSTR,
                           IN_CPNY_ID,
                           GET_AR_STATNO(IN_PERSON_ID, IN_CPNY_ID));

    SELECT COUNT(DISTINCT T.R_TIME)
      INTO var_result2
      FROM AR_MAC_RECORDS_APPLY T1,
           AR_MAC_RECORDS_APPLY_BATCH T
     WHERE T1.RECORD_NO = T.BATCH_RECORD_NO
       AND T1.BATCH_YN = 'Y'
       AND T1.AFFIRM_FLAG = '1'
       AND T.ACTIVITY = '1'
       AND T.CPNY_ID = IN_CPNY_ID
       AND T.PERSON_ID = IN_PERSON_ID
       AND TO_DATE(TO_CHAR(T.R_TIME, 'YYYY/MM/DD'), 'YYYY/MM/DD') BETWEEN
           get_Ar_Start_date(IN_AR_MONTHSTR,
                             IN_CPNY_ID,
                             GET_AR_STATNO(IN_PERSON_ID, IN_CPNY_ID)) AND
           get_Ar_End_date(IN_AR_MONTHSTR,
                           IN_CPNY_ID,
                           GET_AR_STATNO(IN_PERSON_ID, IN_CPNY_ID));

    IF var_result IS NULL THEN
      var_result := 0;
    END IF;
    IF var_result2 IS NULL THEN
      var_result2 := 0;
    END IF;
  END IF;
  RETURN var_result + var_result2;
END GET_LOUSHUAKA_CNT;
/

