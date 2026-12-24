CREATE OR REPLACE PROCEDURE "AR_DETAIL_TEMP_PROC"

AUTHID CURRENT_USER IS
  VAR_OUTSTR VARCHAR2(1000) := NULL;
  VAR_EMP VARCHAR2(1000) := NULL;

  VAR_TIME                   DATE := SYSDATE;
  NO_PERMIT EXCEPTION;
   VAR_PERSON_ID VARCHAR2(100) := NULL;

 CURSOR CUR_CPNY IS
   SELECT T.DEPTNO, T.CPNY_ID FROM HR_DEPARTMENT T WHERE  T.DEPT_LEVEL = '1'
   AND T.PARENT_DEPT_NO = '0'
   AND T.USE_YN = 'Y'
   AND T.CPNY_ID <> 'LGESH';
BEGIN

     VAR_OUTSTR  :='';

    /*  FOR CPNY_ROW IN CUR_CPNY LOOP
        BEGIN
           BEGIN
             VAR_EMP :='';
             ar_detail_cal_p( 2015/01/20,
                             2015/01/23,
                  'DEPT',
                  NULL,
                  CPNY_ROW.DEPTNO ,
                  'YES',
                  CPNY_ROW.CPNY_ID ,
                  'ALL',
                  VAR_EMP);
           EXCEPTION
                  WHEN OTHERS THEN
                    RAISE_APPLICATION_ERROR(-20101, '员工 [' || NVL(VAR_EMP,'') || '] 计算发生异常', TRUE);
                    VAR_OUTSTR := to_char(SYSDATE-1,'YYYY-MM-DD')||'日'||  CPNY_ROW.CPNY_ID || '临时计算考勤计算发生异常, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
                  AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
                   VAR_TIME   := SYSDATE;
                  continue;
          END;
          ---删除因为晚发令而存在ar_detail的数据
         --- AR_DELETE_DETAIL_PROC(CPNY_ROW.CPNY_ID);

  VAR_OUTSTR := CPNY_ROW.CPNY_ID|| ' 临时计算考勤考勤' || ' 计算完成, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';

 AUTO_PROC_LOG_PROC('AR_DETAIL_TEMP_PROC',VAR_OUTSTR);
 VAR_TIME   := SYSDATE;
        END;
     END LOOP;
  */
 /* DECLARE


    CURSOR CUR_DATA IS
    SELECT T.AR_DATE_STR, T.PERSON_ID
        FROM AR_DETAIL_LGECH T
      WHERE T.STATUS_CODE = '1375'
         AND T.AR_MONTH_STR = '201412';
 BEGIN
     FOR DATA_ROW IN CUR_DATA LOOP
        BEGIN
           VAR_PERSON_ID := DATA_ROW.PERSON_ID;
          AR_DETAIL_CAL_P(DATA_ROW.AR_DATE_STR ,
                             DATA_ROW.AR_DATE_STR,
                              'EMP',
                              NULL,
                              NULL ,
                              NULL,
                              'LGECH' ,
                              'ALL' ,
                              VAR_PERSON_ID );
           end ;
        end loop;
    */
    /*    ----------------CH ------------------------

         BEGIN
            VAR_EMP :='';
             ar_detail_cal_p('2015/02/01',
                             '2015/03/03',
                  'DEPT',
                  NULL,
                  '198659',
                  'YES',
                  'LGECH' ,
                  'ALL',
                  VAR_EMP);

            VAR_OUTSTR := VAR_EMP|| 'CH特殊考勤' || ' 计算完成, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';

      AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
    EXCEPTION
     WHEN OTHERS THEN
            VAR_OUTSTR := 'CH'||VAR_EMP|| ' 特殊考勤' || ' 计算出错, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
   AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
   END;
    */
   /* ---------------------TA ---------------------- -
     BEGIN
      VAR_EMP :='';
            ar_detail_cal_p('2015/01/20',
                             '2015/03/03',
                  'DEPT',
                  NULL,
                  '106183',
                  'YES',
                  'LGETA' ,
                  'ALL',
                  VAR_EMP);
    VAR_OUTSTR := VAR_EMP|| 'TA特殊考勤' || ' 计算完成, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
      AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
      EXCEPTION
     WHEN OTHERS THEN
            VAR_OUTSTR := VAR_EMP|| 'TA特殊考勤' || ' 计算出错, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
   AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
   END;
   */
      /* ---------------------TR--------------------
      BEGIN
      VAR_EMP :='';
            ar_detail_cal_p('2015/02/20',
                             '2015/03/16',
                  'DEPT',
                  NULL,
                  '106184',
                  'YES',
                  'LGETR' ,
                  'ALL',
                  VAR_EMP);

          VAR_OUTSTR := VAR_EMP|| 'TR特殊考勤' || ' 计算完成, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
          AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
        EXCEPTION
     WHEN OTHERS THEN
            VAR_OUTSTR := VAR_EMP|| 'TR特殊考勤' || ' 计算出错, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
   AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
   END;
     */

    /*-------------------------ND --------------------
       BEGIN
         VAR_EMP :='';
            ar_detail_cal_p('2015/01/20',
                              '2015/02/06',
                  'DEPT',
                  NULL,
                  '206179',
                  'YES',
                  'LGEND' ,
                  'ALL',
                  VAR_EMP);
            VAR_OUTSTR := VAR_EMP|| 'ND特殊考勤' || ' 计算完成, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
        AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
         EXCEPTION
     WHEN OTHERS THEN
            VAR_OUTSTR := VAR_EMP|| 'ND特殊考勤' || ' 计算出错, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
   AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
   END;
     */

   /* ---------------HZ --------------
     BEGIN
         VAR_EMP :='';
            ar_detail_cal_p('2015/01/20',
                              '2015/02/06',
                  'DEPT',
                  NULL,
                  '106174',
                  'YES',
                  'LGEHZ' ,
                  'ALL',
                  VAR_EMP);
            VAR_OUTSTR := VAR_EMP|| 'HZ特殊考勤' || ' 计算完成, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
        AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);

          EXCEPTION
     WHEN OTHERS THEN
            VAR_OUTSTR := VAR_EMP|| 'HZ特殊考勤' || ' 计算出错, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
   AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
   END;
    */
      /* ------  HN ------------
        BEGIN
         VAR_EMP :='';
            ar_detail_cal_p('2015/01/20',
                              '2015/02/06',
                  'DEPT',
                  NULL,
                  '106173',
                  'YES',
                  'LGEHN' ,
                  'ALL',
                  VAR_EMP);
            VAR_OUTSTR := VAR_EMP|| 'HN特殊考勤' || ' 计算完成, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
        AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
         EXCEPTION
     WHEN OTHERS THEN
            VAR_OUTSTR := VAR_EMP|| 'HN特殊考勤' || ' 计算出错, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
   AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
   END;

      */
      /*   ------  HN ------------
        BEGIN
         VAR_EMP :='';
            ar_detail_cal_p('2015/01/20',
                              '2015/03/13',
                  'DEPT',
                  NULL,
                  '106185',
                  'YES',
                  'LGEYT' ,
                  'ALL',
                  VAR_EMP);
            VAR_OUTSTR := VAR_EMP|| 'YT特殊考勤' || ' 计算完成, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
        AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
         EXCEPTION
     WHEN OTHERS THEN
            VAR_OUTSTR := VAR_EMP|| 'YT特殊考勤' || ' 计算出错, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
   AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
   END;
 */
   /* ------  QH ------------
        BEGIN
         VAR_EMP :='';
            ar_detail_cal_p('2015/02/01',
                              '2015/03/16',
                  'DEPT',
                  NULL,
                  '106180',
                  'YES',
                  'LGEQH' ,
                  'ALL',
                  VAR_EMP);
            VAR_OUTSTR := VAR_EMP|| 'QH特殊考勤' || ' 计算完成, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
        AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
         EXCEPTION
     WHEN OTHERS THEN
            VAR_OUTSTR := VAR_EMP|| 'QH特殊考勤' || ' 计算出错, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
   AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
   END;

 */
 ------  QD ------------
        BEGIN
         VAR_EMP :='';
            ar_detail_cal_p('2015/03/20',
                              '2015/03/24',
                  'DEPT',
                  NULL,
                  '106179',
                  'YES',
                  'LGEQD' ,
                  'ALL',
                  VAR_EMP);
            VAR_OUTSTR := VAR_EMP|| 'QD特殊考勤' || ' 计算完成, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
        AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
         EXCEPTION
     WHEN OTHERS THEN
            VAR_OUTSTR := VAR_EMP|| 'QD特殊考勤' || ' 计算出错, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
   AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
   END;

 /*    ------  YT ------------
        BEGIN
         VAR_EMP :='';
            ar_detail_cal_p('2015/02/20',
                              '2015/03/18',
                  'DEPT',
                  NULL,
                  '106185',
                  'YES',
                  'LGEYT' ,
                  'ALL',
                  VAR_EMP);
            VAR_OUTSTR := VAR_EMP|| 'YT特殊考勤' || ' 计算完成, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
        AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
         EXCEPTION
     WHEN OTHERS THEN
            VAR_OUTSTR := VAR_EMP|| 'YT特殊考勤' || ' 计算出错, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
   AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
   END;
  */
  END;
/

