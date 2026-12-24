CREATE OR REPLACE FUNCTION "GET_END_DAY" (in_monthstr VARCHAR2, in_cpny_id VARCHAR2)
   RETURN NUMBER
IS
   v_enday   NUMBER;

  /********************
  Author:      <SYSTEM>
  Create date: <2011-12-29 14:11:19>
  Description: <取得此法人,此考勤月的最后一天>
  Modify :  < Modifier,Date, Description >
  *********************/


BEGIN
   BEGIN
      SELECT A.END_DAY
        INTO v_enday
        FROM AR_STATISTIC_DATE A, AR_STATISTIC_DATE_PARAM B
       WHERE A.STAT_NO = B.STAT_NO
         AND B.CPNY_ID = in_cpny_id
         AND B.START_DATE <= TO_DATE (in_monthstr || '01', 'yyyy-mm-dd')
         AND B.END_DATE >= TO_DATE (in_monthstr || '01', 'yyyy-mm-dd');
   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         v_enday :=
            EXTRACT (DAY FROM   TO_DATE (   TO_CHAR (TO_NUMBER (in_monthstr) + 1)
                                         || '01',
                                         'yyyy-mm-dd'
                                        )
                              - 1
                    );
      WHEN OTHERS
      THEN
         -- Consider logging the error and then re-raise
         RAISE;
   END;

   RETURN v_enday;
END ;
/

