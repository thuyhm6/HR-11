CREATE OR REPLACE PROCEDURE "CON_APPL_DATA_PROC" (V_SUBSD_CD IN VARCHAR2) is

  v_att_appl_seq VARCHAR2(20);

  CURSOR CUR_HOLIDAY IS
	select AV.*
  from (
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140901' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140902' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
 AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140903' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140904' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140905' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140906' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140907' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140908' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
 AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140909' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140910' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140911' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
 AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140912' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140913' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140914' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140915' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140916' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
 AND  A.SUBSD_CD  = V_SUBSD_CD
 UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
      substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140917' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140918' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140919' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140920' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
 UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140921' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140922' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140923' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140924' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140925' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140926' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140927' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
 AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140928' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
 AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140929' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140930' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141001' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141002' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141003' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141004' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141005' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141006' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141007' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141008' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141009' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141010' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
 AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141011' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141012' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141013' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141014' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141015' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141016' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
        UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141017' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141018' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
UNION

/*休假申请数据 */
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD NOT IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141019' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  /*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*/
  AND  A.SUBSD_CD  = V_SUBSD_CD
       ) AV ;--130

 BEGIN
  /* INSERT 所有法人非加班的通过审批的考勤申请记录*/

	FOR V_DATA IN CUR_HOLIDAY LOOP

		  v_att_appl_seq := NULL;

	    SELECT att_appl_seq
			  INTO v_att_appl_seq
			  FROM CON_APP_HOLIDAY_DETAIL
			 WHERE att_appl_seq = V_DATA.att_appl_seq;

			IF v_att_appl_seq IS NOT NULL THEN

			   INSERT INTO CON_APP_HOLIDAY_DETAIL
				 (att_appl_seq  ,
          cnpy_id       ,
          empid         ,
          apply_no      ,
          person_id     ,
          att_cd        ,
          apply_type    ,
          apply_date    ,
          from_time     ,
          from_time_day ,
          from_time_time,
          to_time       ,
          to_time_day   ,
          to_time_time  ,
          apply_deduct  ,
          create_date   ,
          created_by    ,
          update_date   ,
          updated_by    ,
          activity      ,
          orderno       ,
          quantity      ,
          unit          ,
          att_appl_dtime)
				 VALUES
				 (
				 V_DATA.att_appl_seq,
       V_DATA.cnpy_id,
       V_DATA.empid,
       V_DATA.APPLY_NO ,
       V_DATA.PERSON_ID ,
       V_DATA.ATT_CD,
       V_DATA.APPLY_TYPE ,
       V_DATA.APPLY_DATE ,
       V_DATA.FROM_TIME ,
       V_DATA.FROM_TIME_DAY,
       V_DATA.FROM_TIME_TIME,
       V_DATA.TO_TIME,
       V_DATA.TO_TIME_DAY,
       V_DATA.TO_TIME_TIME,
       V_DATA.APPLY_DEDUCT ,
       V_DATA.CREATE_DATE ,
       V_DATA.CREATED_BY,
       V_DATA.UPDATE_DATE ,
       V_DATA.UPDATED_BY ,
       V_DATA.ACTIVITY ,
       V_DATA.ORDERNO ,
       V_DATA.QUANTITY,
       V_DATA.UNIT ,
			 V_DATA.att_appl_dtime);

			END IF;

	END LOOP;



  /* INSERT 所有法人加班的通过审批的考勤申请记录(申请加班的开始日期和结束日期是一致的)*/
/*INSERT INTO CON_APP_OT_DETAIL
select ax.*
  from (
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140901' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            )
UNION

SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140902' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140903' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140904' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140905' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140906' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140907' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140908' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140909' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140910' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140911' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140912' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140913' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140914' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140915' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140916' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
        UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140917' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140918' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140919' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140920' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)    --367
 UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140921' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140922' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
      substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140923' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140924' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140925' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140926' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140927' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140928' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140929' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140930' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141001' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141002' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141003' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141004' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141005' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141006' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
      substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141007' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141008' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141009' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141010' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141011' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141012' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
      substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141013' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141014' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141015' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141016' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
        UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141017' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141018' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141019' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  \*AND A.att_appl_dtime>=to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS')
  AND a.att_END_dtime >= to_date('20140920','yyyymmdd')
  and a.UPDT_DTIME between to_date('20140920 00:00:00','yyyymmdd hh24:MI:SS') and to_date('20140925 09:00:00','yyyymmdd hh24:MI:SS')*\
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            \*AND (a.TENU_STAT = 'W'
        OR a.RETIR_DATE >= '20140101')*\)
        ) ax
    WHERE FROM_TIME_DAY=TO_TIME_DAY
      and NOT EXISTS (
          SELECT E.ATT_APPL_SEQ
    FROM CON_APP_OT_DETAIL E
    WHERE E.CNPY_ID = V_SUBSD_CD
		  AND e.att_appl_seq = ax.att_appl_seq
      );   --1



\* INSERT 所有法人加班的通过审批的考勤申请记录(申请加班的开始日期和结束日期是不一致的)*\
BEGIN
  FOR C_APPL IN (

    select AY.att_appl_seq
  from (
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140901' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            )
UNION

SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140902' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140903' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140904' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140905' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140906' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140907' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140908' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140909' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140910' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140911' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140912' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140913' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140914' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140915' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140916' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
        UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140917' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140918' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140919' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140920' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )    --367
 UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140921' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140922' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
      substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140923' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140924' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140925' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140926' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140927' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140928' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140929' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20140930' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141001' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141002' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141003' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141004' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141005' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141006' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
      substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141007' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141008' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141009' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141010' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141011' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141012' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
      substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141013' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141014' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')

  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
           )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141015' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141016' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            )
        UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141017' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141018' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            )
UNION

\*加班申请数据 *\
SELECT a.att_appl_seq,
       a.subsd_cd cnpy_id,
       empno empid,
       'C' || TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') APPLY_NO ,
       ''PERSON_ID ,
       A.ATT_CD,
       (SELECT cn_cd_nm
          FROM Sys_Com_Cd@DL_CHRSPROD
         WHERE gr_cd = 'TC001'
           AND cd = a.att_cd) APPLY_TYPE ,
       TO_CHAR(a.att_strt_dtime,'YYYY/MM/DD') APPLY_DATE ,
       TO_CHAR(a.att_strt_dtime,'YYYYMMDD HH24:MI:SS') FROM_TIME ,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) FROM_TIME_DAY,
       substr(to_char(a.att_strt_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) FROM_TIME_TIME,
       TO_CHAR(a.att_end_dtime,'YYYYMMDD HH24:MI:SS') TO_TIME,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),1,10) TO_TIME_DAY,
       substr(to_char(a.att_end_dtime,'yyyy/mm/dd hh24:mi:ss'),12,10) TO_TIME_TIME,
       0 APPLY_DEDUCT ,
       a.rgst_dtime CREATE_DATE ,
       a.empno CREATED_BY,
       a.updt_dtime UPDATE_DATE ,
       a.updt_user UPDATED_BY ,
       1 ACTIVITY ,
       '' ORDERNO ,
       DECODE(a.subsd_cd,'LGECH', a.appl_val*60 , a.appl_val) QUANTITY,
       DECODE(a.subsd_cd,'LGECH','MINUTE','HOUR') UNIT,
       A.att_appl_dtime
 FROM att_att_appl@DL_CHRSPROD a,
      att_att_master@DL_CHRSPROD b
WHERE a.SUBSD_CD =b.subsd_cd
  AND a.att_cd = b.att_cd
  AND A.ATT_CD IN ('ZAE0','ZAG0','ZAH0','ZAS0','ZAY0','ZHGW','ZHHS','ZHHW','ZHSW','ZLYW')
  AND a.stat_tp = 'A'
  AND '20141019' BETWEEN TO_CHAR(A.ATT_STRT_DTIME,'YYYYMMDD') AND TO_CHAR(A.ATT_END_DTIME,'YYYYMMDD')
  AND (a.subsd_cd , a.empno) IN
       (
       SELECT subsd_cd,empno
          FROM inf_emp@DL_CHRSPROD a
         WHERE A.SUBSD_CD  = V_SUBSD_CD
            )
        ) AY
    WHERE FROM_TIME_DAY<>TO_TIME_DAY
      and NOT EXISTS (
          SELECT E.ATT_APPL_SEQ
    FROM con_app_holiday_detail E
    WHERE E.CNPY_ID = V_SUBSD_CD
		  AND e.att_appl_seq = ay.att_appl_seq
      )
)

  LOOP

  BEGIN
     INSERT INTO CON_APP_OT_DETAIL
          SELECT AZ.ATT_APPL_SEQ,
       AZ.SUBSD_CD,
       AZ.EMPNO,
       'C' || TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS') APPLY_NO,
       '' PERSON_ID,
       AZ.ATT_CD,
       D.CN_CD_NM APPLY_TYPE,
       to_date(AZ.APPL_DAY, 'yyyy/mm/dd') APPL_DATE,
       AZ.att_strt_dtime FROM_TIME,
       substr(to_char(AZ.att_strt_dtime, 'yyyy/mm/dd hh24:mi:ss'), 1, 10) FROM_TIME_DAY,
       substr(to_char(AZ.att_strt_dtime, 'yyyy/mm/dd hh24:mi:ss'), 12, 10) FROM_TIME_TIME,
       AZ.att_end_dtime TO_TIME,
       substr(to_char(AZ.att_end_dtime, 'yyyy/mm/dd hh24:mi:ss'), 1, 10) TO_TIME_DAY,
       substr(to_char(AZ.att_end_dtime, 'yyyy/mm/dd hh24:mi:ss'), 12, 10) TO_TIME_TIME,
       0 APPLY_DEDUCT,
       AZ.rgst_dtime CREATE_DATE,
       AZ.empno CREATED_BY,
       AZ.updt_dtime UPDATE_DATE,
       AZ.updt_user UPDATED_BY,
       1 ACTIVITY,
       '' ORDERNO,
       DECODE(AZ.subsd_cd, 'LGECH', AZ.appl_val * 60, AZ.appl_val) QUANTITY,
       DECODE(AZ.subsd_cd, 'LGECH', 'MINUTE', 'HOUR') UNIT,
       AZ.ATT_APPL_DTIME
  FROM (SELECT ATT_APPL_SEQ,
               EMPNO,
               ATT_CD,
               APPL_DAY,
               PKG_ATT_INFO.F_GET_ATT_MON@DL_CHRSPROD('LGECH', '2', APPL_DAY) APPL_ATT_MON,
               DECODE(APPL_DAY,
                      TO_CHAR(ATT_STRT_DTIME, 'YYYYMMDD'),
                      TO_CHAR(ATT_STRT_DTIME, 'HH24MI'),
                      PKG_ATT_INFO.F_GET_STAND_IN_OUT_TIME@DL_CHRSPROD('LGECH',
                                                           'CH102834',
                                                           APPL_DAY,
                                                           'I')) TM_STAR,
               DECODE(APPL_DAY,
                      TO_CHAR(ATT_END_DTIME, 'YYYYMMDD'),
                      TO_CHAR(ATT_END_DTIME, 'HH24MI'),
                      PKG_ATT_INFO.F_GET_STAND_IN_OUT_TIME@DL_CHRSPROD('LGECH',
                                                           'CH102834',
                                                           APPL_DAY,
                                                           'O')) TM_END,
               STAT_TP,
               ATT_STRT_DTIME,
               ATT_END_DTIME,
               SUBSD_CD,
               ATT_APPL_DTIME,
               appl_val,
               RGST_DTIME,
               updt_dtime,
               updt_USER
          FROM (SELECT TO_CHAR(A.ATT_STRT_DTIME +
                                (ROWNUM - FLOOR((ROWNUM - 1) / 100) * 100) - 1,
                                'YYYYMMDD') APPL_DAY,
                        A.ATT_STRT_DTIME +
                        (ROWNUM - FLOOR((ROWNUM - 1) / 100) * 100) - 1 APPL_DAY_DT,
                        A.*
                   FROM ATT_ATT_APPL@DL_CHRSPROD A,
                        (SELECT ROWNUM R FROM DUAL CONNECT BY ROWNUM <= 100) B
                  WHERE   A.ATT_APPL_SEQ = C_APPL.ATT_APPL_SEQ
               AND A.USE_YN IN ('Y', 'T') \*申请了年假又来上班的，将申请记录use_yn变成N 090521 guwq*\
                 )
         WHERE APPL_DAY_DT <= ATT_END_DTIME) AZ,
       SYS_COM_CD@DL_CHRSPROD D
 WHERE D.GR_CD = 'TC001'
   AND D.CD = AZ.ATT_CD;
       EXCEPTION

        WHEN OTHERS THEN
          SYS_PROCESS_ERROR('LGE',
                            'CONV_APPL_DATA_PROC',
                            'CONV_APP_OT_DETAIL',
                            'INSERT',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
          ROLLBACK;
          DBMS_OUTPUT.PUT_LINE('CONV_APP_OT_DETAIL: ' ||SQLCODE||': '|| SQLERRM);

       END;
  END LOOP ;
 END;
 */
end CON_APPL_DATA_PROC;
/

