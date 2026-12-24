CREATE OR REPLACE PROCEDURE "DATA_CHECK_ATT_DAILY_TEMP_0" (P_SUBSD_CD IN VARCHAR2
                                                       ,P_FROM_DATE IN VARCHAR2
                                                       ,P_TO_DATE IN VARCHAR2) IS
/********************************************************************************************
  REVISIONS:
  Ver        Date            Author               Description
  ---------  ----------  ---------------  ------------------------------------
  1.0        2014-10-24     FanYL        1. Check conversion data of ATT DAILY with CHRS 1
 ********************************************************************************************/
  V_CNT    NUMBER := 0;
  V_SPEC   VARCHAR2(50)   ;
  V_D_HOUR NUMBER;

 /** CURSOR CUR_DATA IS
  SELECT *
    FROM mgr_chrs.chrs2_check_att_daily_temp@dl_chrsprod
   WHERE SUBSD_CD = P_SUBSD_CD
     AND ATT_DAY BETWEEN P_FROM_DATE AND P_TO_DATE;
**/
BEGIN

  DELETE FROM DATA_CHECK_ATT_TEMP_1
  WHERE SUBSD_CD = P_SUBSD_CD
    AND ATT_DATE BETWEEN P_FROM_DATE AND P_TO_DATE;

  FOR V_DATA IN CUR_DATA LOOP

    V_CNT := V_CNT + 1;

    IF V_DATA.SUBSD_CD = 'LGETA' THEN
       BEGIN
       SELECT decode(l.att_cd,'ZAY0','特殊加班(平日)'
                             ,'ZAH0','特殊加班(周末)'
                             ,'ZAS0','特殊加班(周末)'
                             ,'ZAG0','特殊加班(法定日)','特殊加班(平日)'),
              MAX(L.APPL_VAL)
         INTO V_SPEC,V_D_HOUR
         FROM MGR_CHRS.ATT_ATT_APPL@dl_chrsprod L
            , MGR_CHRS.sys_com_cd@dl_chrsprod a
        WHERE L.SUBSD_CD='LGETA'
          and a.gr_cd = 'TC001'
          and a.cd = l.att_cd
          and l.stat_tp = 'A'
          and l.use_yn in ('Y','P')
          and l.stat_tp='A'
          and l.att_cd IN ('ZAY0','ZAH0','ZAS0','ZAG0')
          AND L.EMPNO= V_DATA.EMPNO
          and to_char(l.att_strt_dtime,'rrrrmmdd') = V_DATA.ATT_DAY
        GROUP BY decode(l.att_cd,'ZAY0','特殊加班(平日)'
                             ,'ZAH0','特殊加班(周末)'
                             ,'ZAS0','特殊加班(周末)'
                             ,'ZAG0','特殊加班(法定日)','特殊加班(平日)');
       EXCEPTION
         WHEN NO_DATA_FOUND THEN V_D_HOUR := 0;
       END;
       IF V_D_HOUR > 0 THEN
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,V_SPEC
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,V_D_HOUR
                  ,V_DATA.IDCARD_YN  );
       END IF;
/*       BEGIN
       SELECT MAX(L.APPL_VAL)
         INTO V_D_HOUR
         FROM MGR_CHRS.ATT_ATT_APPL@dl_chrsprod L
            , MGR_CHRS.sys_com_cd@dl_chrsprod a
        WHERE L.SUBSD_CD='LGETA'
          and a.gr_cd = 'TC001'
          and a.cd = l.att_cd
          and l.stat_tp = 'A'
          and l.use_yn in ('Y','P')
          and l.stat_tp='A'
          and l.att_cd IN ('ZAH0','ZAS0') --ZAH0	周末延时0.5  ZAS0	星期六延时0.5
          AND L.EMPNO= V_DATA.EMPNO
          and to_char(l.att_strt_dtime,'rrrrmmdd') = V_DATA.ATT_DAY;
       EXCEPTION
         WHEN NO_DATA_FOUND THEN V_D_HOUR := 0;
       END;
       IF V_D_HOUR > 0 THEN
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'特殊加班(周末)'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,V_D_HOUR
                  ,V_DATA.IDCARD_YN  );
       END IF;
       BEGIN
       SELECT MAX(L.APPL_VAL)
         INTO V_D_HOUR
         FROM MGR_CHRS.ATT_ATT_APPL@dl_chrsprod L
            , MGR_CHRS.sys_com_cd@dl_chrsprod a
        WHERE L.SUBSD_CD='LGETA'
          and a.gr_cd = 'TC001'
          and a.cd = l.att_cd
          and l.stat_tp = 'A'
          and l.use_yn in ('Y','P')
          and l.stat_tp='A'
          and l.att_cd = 'ZAG0'  --ZAG0	法定延时0.5
          AND L.EMPNO= V_DATA.EMPNO
          and to_char(l.att_strt_dtime,'rrrrmmdd') = V_DATA.ATT_DAY;
       EXCEPTION
         WHEN NO_DATA_FOUND THEN V_D_HOUR := 0;
       END;
       IF V_D_HOUR > 0 THEN
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'特殊加班(法定日)'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,V_D_HOUR
                  ,V_DATA.IDCARD_YN  );
       END IF;*/

    END IF;

    IF V_DATA.ATT_NAME = '正常出勤' THEN

       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,V_DATA.ATT_NAME
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,V_DATA.STD_HOUR
                  ,V_DATA.IDCARD_YN );

       IF V_DATA.LATE_HOUR > 0 THEN
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'迟到'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,V_DATA.LATE_HOUR
                  ,V_DATA.IDCARD_YN );
       END IF;

       IF V_DATA.EARLY_LEAV_HOUR > 0 THEN
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'早退'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,V_DATA.EARLY_LEAV_HOUR
                  ,V_DATA.IDCARD_YN );
       END IF;

       IF V_DATA.OT_HOUR > 0 THEN
           INSERT INTO DATA_CHECK_ATT_TEMP_1
               VALUES (V_DATA.SUBSD_CD
                      ,V_DATA.EMPNO
                      ,V_DATA.CN_NM
                      ,V_DATA.JOB_TP
                      ,V_DATA.JOB_NAME
                      ,V_DATA.ORG_ID
                      ,V_DATA.CN_ORG_NM
                      ,V_DATA.ATT_DAY
                      ,V_DATA.ATT_MON
                      ,V_DATA.ATT_CD
                      ,'平时加班(付薪)'
                      ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                      ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                      ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                      ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                      ,V_DATA.OT_HOUR
                      ,V_DATA.IDCARD_YN );
       END IF;

    END IF;

    IF V_DATA.ATT_NAME IN ('年休假','福利年休假') THEN

       IF V_DATA.ETC_HOUR >= 8 THEN
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,DECODE(V_DATA.ATT_NAME,'年休假','法定年假'
                                         ,'福利年休假','福利年假',V_DATA.ATT_NAME)
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,8
                  ,V_DATA.IDCARD_YN  );
       ELSE
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,DECODE(V_DATA.ATT_NAME,'年休假','法定年假'
                                         ,'福利年休假','福利年假',V_DATA.ATT_NAME)
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,V_DATA.ETC_HOUR
                  ,V_DATA.IDCARD_YN  );
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'正常出勤'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,8 - V_DATA.ETC_HOUR
                  ,V_DATA.IDCARD_YN  );
       END IF;

       IF V_DATA.OT_HOUR > 0 THEN
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'平时加班(付薪)'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,V_DATA.OT_HOUR
                  ,V_DATA.IDCARD_YN );
       END IF;

    END IF;

    IF V_DATA.ATT_NAME = '事假' THEN

       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'事假'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,V_DATA.ETC_HOUR
                  ,V_DATA.IDCARD_YN );

       IF V_DATA.ETC_HOUR < 8 THEN
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'正常出勤'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,8 - V_DATA.ETC_HOUR
                  ,V_DATA.IDCARD_YN );
       END IF;

    END IF;

    IF V_DATA.ATT_NAME = '旷工' THEN

       IF V_DATA.ETC_HOUR = 8 OR V_DATA.ETC_HOUR = 0 THEN
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'旷工'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,8
                  ,V_DATA.IDCARD_YN  );
       ELSE
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'旷工'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,V_DATA.ETC_HOUR
                  ,V_DATA.IDCARD_YN  );
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'正常出勤'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,8-V_DATA.ETC_HOUR
                  ,V_DATA.IDCARD_YN  );
       END IF;

    END IF;

    IF V_DATA.ATT_NAME = '休职/待岗' THEN

       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'休职' --'事假'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,8
                  ,V_DATA.IDCARD_YN );

    END IF;

    IF V_DATA.ATT_NAME IN ('出差','工伤假','季节休假','探亲假') THEN

       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,V_DATA.ATT_NAME
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,V_DATA.ETC_HOUR
                  ,V_DATA.IDCARD_YN  );

    END IF;

    IF V_DATA.ATT_NAME IN ('市内外出','长期病假','病假','产前检查假','使用周末调休','调休','休业') THEN

       IF V_DATA.ETC_HOUR >= 8 OR V_DATA.ETC_HOUR = 0 THEN
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,DECODE(V_DATA.ATT_NAME,'市内外出','外出'
                                         ,'产前检查假','产期检查假'
                                         ,'使用周末调休','加班调休'
                                         ,'调休','加班调休',V_DATA.ATT_NAME)
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,8
                  ,V_DATA.IDCARD_YN  );
       ELSE
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,DECODE(V_DATA.ATT_NAME,'市内外出','外出'
                                         ,'产前检查假','产期检查假'
                                         ,'使用周末调休','加班调休'
                                         ,'调休','加班调休',V_DATA.ATT_NAME)
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,V_DATA.ETC_HOUR
                  ,V_DATA.IDCARD_YN  );
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'正常出勤'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,8-V_DATA.ETC_HOUR
                  ,V_DATA.IDCARD_YN  );
       END IF;
       IF V_DATA.OT_HOUR > 0 THEN
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'平时加班(付薪)'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,V_DATA.OT_HOUR
                  ,V_DATA.IDCARD_YN );
       END IF;

    END IF;

    IF V_DATA.ATT_NAME IN ('产假','婚假','丧假','流产假','护理假/陪产假','公假') THEN

       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,V_DATA.ATT_NAME
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,DECODE(V_DATA.ETC_HOUR,0,8,V_DATA.ETC_HOUR)
                  ,V_DATA.IDCARD_YN  );

       IF V_DATA.OT_HOUR > 0 THEN
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'平时加班(付薪)'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,V_DATA.OT_HOUR
                  ,V_DATA.IDCARD_YN );
       END IF;

    END IF;

    IF V_DATA.ATT_NAME = '妇女节/青年节' THEN

       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,V_DATA.ATT_NAME
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,4
                  ,V_DATA.IDCARD_YN  );
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'正常出勤'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,4
                  ,V_DATA.IDCARD_YN  );

    END IF;

    IF V_DATA.ATT_NAME = '哺乳假' THEN

       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,V_DATA.ATT_NAME
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,1
                  ,V_DATA.IDCARD_YN  );
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'正常出勤'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,7
                  ,V_DATA.IDCARD_YN  );

    END IF;

    IF V_DATA.ATT_NAME IN ('周末休息','法定休息日','星期六休息','倒班休息','公司休息日') THEN

       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'休息'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,V_DATA.STD_HOUR
                  ,V_DATA.IDCARD_YN  );

    END IF;

    IF V_DATA.ATT_NAME = '外部培训' THEN

       IF V_DATA.ETC_HOUR = 0 OR V_DATA.ETC_HOUR >= 8 THEN
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,DECODE(V_DATA.ATT_NAME,'外部培训','培训',V_DATA.ATT_NAME)
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,8
                  ,V_DATA.IDCARD_YN  );
        ELSE
        INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,DECODE(V_DATA.ATT_NAME,'外部培训','培训',V_DATA.ATT_NAME)
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,V_DATA.ETC_HOUR
                  ,V_DATA.IDCARD_YN  );
        INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'正常出勤'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,8-V_DATA.ETC_HOUR
                  ,V_DATA.IDCARD_YN  );
        END IF;

    END IF;

    IF V_DATA.ATT_NAME IN ('周末出勤(加班费)','周末出勤(转调休)','星期六出勤') THEN

       IF V_DATA.OT_HOUR > 0 THEN
         INSERT INTO DATA_CHECK_ATT_TEMP_1
             VALUES (V_DATA.SUBSD_CD
                    ,V_DATA.EMPNO
                    ,V_DATA.CN_NM
                    ,V_DATA.JOB_TP
                    ,V_DATA.JOB_NAME
                    ,V_DATA.ORG_ID
                    ,V_DATA.CN_ORG_NM
                    ,V_DATA.ATT_DAY
                    ,V_DATA.ATT_MON
                    ,V_DATA.ATT_CD
                    ,DECODE(V_DATA.ATT_NAME,'周末出勤(加班费)','周末加班(付薪)'
                                           ,'周末出勤(转调休)','周末加班(调休)'
                                           ,'星期六出勤','周末加班(付薪)',V_DATA.ATT_NAME)
                    ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                    ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                    ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                    ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                    ,V_DATA.OT_HOUR
                    ,V_DATA.IDCARD_YN  );
       ELSE
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'休息'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,8 - V_DATA.OT_HOUR
                  ,V_DATA.IDCARD_YN  );
       END IF;

    END IF;

    IF V_DATA.ATT_NAME = '法定假工作' THEN

       IF V_DATA.OT_HOUR > 0 THEN

       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,DECODE(V_DATA.ATT_NAME,'法定假工作','法定假加班(付薪)',V_DATA.ATT_NAME)
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,V_DATA.OT_HOUR
                  ,V_DATA.IDCARD_YN  );
       ELSE
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'休息'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,8 - V_DATA.OT_HOUR
                  ,V_DATA.IDCARD_YN  );
       END IF;

    END IF;

    IF V_DATA.ATT_NAME IN ('迟到1','迟到2','迟到3','早退1','早退2','早退3') THEN

       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'正常出勤'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,V_DATA.WORK_HOUR
                  ,V_DATA.IDCARD_YN  );
       IF V_DATA.OT_HOUR > 0 THEN
       INSERT INTO DATA_CHECK_ATT_TEMP_1
           VALUES (V_DATA.SUBSD_CD
                  ,V_DATA.EMPNO
                  ,V_DATA.CN_NM
                  ,V_DATA.JOB_TP
                  ,V_DATA.JOB_NAME
                  ,V_DATA.ORG_ID
                  ,V_DATA.CN_ORG_NM
                  ,V_DATA.ATT_DAY
                  ,V_DATA.ATT_MON
                  ,V_DATA.ATT_CD
                  ,'平时加班(付薪)'
                  ,DECODE(V_DATA.IN_DATE,'----','',V_DATA.IN_DATE)
                  ,DECODE(V_DATA.IN_TM,'----','',V_DATA.IN_TM)
                  ,DECODE(V_DATA.OUT_DATE,'----','',V_DATA.OUT_DATE)
                  ,DECODE(V_DATA.OUT_TM,'----','',V_DATA.OUT_TM)
                  ,V_DATA.OT_HOUR
                  ,V_DATA.IDCARD_YN );
       END IF;

    END IF;

  END LOOP;

  COMMIT;
  DBMS_OUTPUT.PUT_LINE(V_CNT || ' Rows | ' || TO_CHAR(SQLCODE) || ' | ' || SQLERRM);

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20004, 'Data Not Found');
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE(TO_CHAR(SQLCODE) || ' | ' || SQLERRM);
    ROLLBACK;

END;
/

