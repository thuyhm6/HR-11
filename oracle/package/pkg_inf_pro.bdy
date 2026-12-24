CREATE OR REPLACE PACKAGE BODY "PKG_INF_PRO" IS
  /******************************************************************************
     NAME:       PKG_INF_PRO
     PURPOSE:    接口专用

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-11-10    weizhengchen       1. Created this package body.
  /******************************************************************************/

  /************************
  记录JOB日志
  *************************/
  procedure PR_LOG_INFO(V_CPNY_ID  VARCHAR2,
                        V_JOB_NAME VARCHAR2,
                        V_REMARK   VARCHAR2,
                        V_LOG_INFO VARCHAR2) IS
  BEGIN
    INSERT INTO SY_LOG_INFO
      (CPNY_ID, TYPE_NAME, YYYYMMDD, START_TIME, REMARK, ERROR_INFO)
    VALUES
      (V_CPNY_ID,
       V_JOB_NAME,
       TO_CHAR(SYSDATE, 'YYYYMMDD'),
       SYSDATE,
       V_REMARK,
       V_LOG_INFO);
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
  END;

  /************************
  同步GMES接口数据
  
  HMT_20240102 2024/01/02 MR Hiệp yêu cầu nếu là ngày nghỉ - 141440 thì để là DY // 2024/02/27 bo
  *************************/
  procedure PR_SYNC_GMES_INFO IS
    V_OFFSET NUMBER := 11;
  BEGIN
    
    PR_SYNC_CODEINFO_MDG_INFO;
    PR_SYNC_DEPTINFO_MDG_INFO;
    PR_SYNC_EMPINFO_MDG_INFO;
    
    --先删除数据
    DELETE FROM INF_OTGMES_OUT_GMES_V;
    -- WHERE DATES >= TO_CHAR(SYSDATE - V_OFFSET, 'YYYYMMDD');
    --同步加班数据
    INSERT INTO INF_OTGMES_OUT_GMES_V
      (COMPANY,
       COMPANYCODE,
       GEN,
       DATES,
       STARTTIME,
       ENDTIME,
       WORKINGTIME,
       OVERTIME,
       STARTTIME2,
       ENDTIME2,
       OVERTIME2,
       REASON,
       LASTUPDATE,
       LASTUPDATEUSER)
      SELECT COMPANY,
             COMPANY_CODE,
             EMPID,
             AR_DATE_STR,
             CASE
               WHEN NVL(MAX(OT), 0) = 0 THEN
                MIN(FROM_TIME)
               ELSE
                MIN(OT_FROM_TIME)
             END,
             CASE
               WHEN NVL(MAX(ZCCQ), 0) = 0 AND NVL(MAX(OT), 0) = 0 THEN
                MIN(FROM_TIME)
               WHEN NVL(MAX(OT), 0) <> 0 THEN
                MAX(OT_TO_TIME)
               ELSE
                MAX(TO_TIEM)
             END,
             NVL(MAX(ZCCQ), 0),
             NVL(MAX(OT), 0),
             '',
             '',
             '0',             --overtime2
  --          NVL(MAX(OT), 0), overtime2
             '',
             MAX(UPDATE_DATE),
             MAX(UPDATED_BY)
        FROM (SELECT 'HTSV' COMPANY,
                     'EB07' COMPANY_CODE,           --COMPANY_CODE  待更新
                     HR.EMPID,
                     REPLACE(AR.AR_DATE_STR, '/', '') AR_DATE_STR,
                     (SELECT TO_CHAR(TO_DATE(AR.AR_DATE_STR, 'YYYY/MM/DD') + MIN(AR_SHIFT020.BEGIN_DAY_OFFSET), 'YYYYMMDD') ||
                             TO_CHAR(MIN(AR_SHIFT020.FROM_TIME + AR_SHIFT020.BEGIN_DAY_OFFSET), 'HH24MI')
                        FROM AR_SHIFT020 AR_SHIFT020
                       WHERE SHIFT_NO = AR.SHIFT_NO) FROM_TIME,
                     CASE WHEN AR.ITEM_NO = 141440 THEN TO_CHAR(MIN(AR.FROM_TIME), 'YYYYMMDDHH24MI')
                       ELSE (SELECT TO_CHAR(TO_DATE(AR.AR_DATE_STR, 'YYYY/MM/DD') + MAX(AR_SHIFT020.END_DAY_OFFSET), 'YYYYMMDD') ||
                                TO_CHAR(MAX(AR_SHIFT020.TO_TIME + AR_SHIFT020.END_DAY_OFFSET), 'HH24MI')
                           FROM AR_SHIFT020 AR_SHIFT020
                          WHERE SHIFT_NO = AR.SHIFT_NO)
                     END TO_TIEM,
                     CASE WHEN AR.ITEM_NO IN (90000295, 90000296, 90000297, 90000298, 90000299, 90000300, 90000301) THEN --141444, 141445, 141446, 141452
                        TO_CHAR(MIN(AR.FROM_TIME), 'YYYYMMDDHH24MI')
                     END OT_FROM_TIME,
                     CASE WHEN AR.ITEM_NO IN (90000295, 90000296, 90000297, 90000298, 90000299, 90000300, 90000301) AND MIN(AR.FROM_TIME) > MIN(AR.TO_TIME) THEN
                        TO_CHAR(MIN(AR.TO_TIME + 1), 'YYYYMMDDHH24MI')
                       WHEN AR.ITEM_NO IN (90000295, 90000296, 90000297, 90000298, 90000299, 90000300, 90000301) AND MIN(AR.FROM_TIME) <= MIN(AR.TO_TIME) THEN
                        TO_CHAR(MIN(AR.TO_TIME), 'YYYYMMDDHH24MI')
                     END OT_TO_TIME,  /*加班时间*/
                     ROUND(MAX(SHIFT.SHIFT_LENGTH) * 60,0) ZCCQ,
                     DECODE(AR.ITEM_NO,
                            '90000295',
                            NVL(MAX(AR.QUANTITY), 0) * 60,
                            '90000296',
                            NVL(MAX(AR.QUANTITY), 0) * 60,
                            '90000297',
                            NVL(MAX(AR.QUANTITY), 0) * 60,
                            '90000298',
                            NVL(MAX(AR.QUANTITY), 0) * 60,
                            '90000299',
                            NVL(MAX(AR.QUANTITY), 0) * 60,
                            '90000300',
                            NVL(MAX(AR.QUANTITY), 0) * 60,
                            '90000301',
                            NVL(MAX(AR.QUANTITY), 0) * 60) OT,
                     NVL(MAX(AR.UPDATE_DATE), MAX(AR.CREATE_DATE)) UPDATE_DATE,
                     MAX(NVL(AR.UPDATED_BY, AR.CREATED_BY)) UPDATED_BY
                FROM AR_DETAIL_HTSV AR,
                     HR_EMPLOYEE          HR,
                     AR_SHIFT010          SHIFT
               WHERE AR.PERSON_ID = HR.PERSON_ID
                 AND AR.SHIFT_NO = SHIFT.SHIFT_NO
                 AND AR.AR_DATE_STR BETWEEN
                     TO_CHAR(SYSDATE - V_OFFSET, 'YYYY/MM/DD') AND
                     TO_CHAR(SYSDATE, 'YYYY/MM/DD')
                 AND AR.ITEM_NO IN (90000295,90000296,90000297,90000298,90000299,90000300,90000301)
                    --AND AR.ITEM_NO IN (141439, 141440, 141444, 141445, 141446, 141452)
                 AND NOT EXISTS
               (SELECT 1
                        FROM INF_OTGMES_OUT_GMES_V INF
                       WHERE INF.GEN = HR.EMPID
                         AND INF.DATES = REPLACE(AR.AR_DATE_STR, '/', ''))
                 AND AR.ACTIVITY = 1
                 AND HR.EMPID NOT LIKE '111111%'
                 --AND AR.DELETE_FLAG = 1
                 --AND AR.NULL_FLAG = 1
               GROUP BY HR.EMPID, AR.AR_DATE_STR, AR.ITEM_NO, AR.SHIFT_NO)
       GROUP BY COMPANY, COMPANY_CODE, EMPID, AR_DATE_STR;

    PR_LOG_INFO('ALL', '同步GMES加班数据', '执行成功', '');

    --先删除数据
    DELETE FROM INF_ABSGMES_OUT_GMES_V;
    -- WHERE DATES >= TO_CHAR(SYSDATE - V_OFFSET, 'YYYYMMDD');
    --考勤数据同步GMES
    INSERT INTO INF_ABSGMES_OUT_GMES_V
      (COMPANY,
       COMPANYCODE,
       GEN,
       DATES,
       TIMECODE,
       DOCNUM,
       TIMENM,
       EMPSTATCODE,
       STARTTIME,
       ENDTIME,
       ABSTIME,
       LASTUPDATE,
       LASTUPDATEUSER)
      SELECT 'HTSV',
             'EB07',              --待更新COMPANYCODE
             EMPID,
             AR_DATE_STR,
             ITEM_NO,
             '1',
             '',
             --DECODE(ITEM_NO, '141440', 'DY', GMES_CODE_NO), --HMT_20240102
             GMES_CODE_NO,
             CASE
               WHEN FROM_TIME IS NULL
                 THEN
                    SHIFT_FROM_TIME
               WHEN FROM_TIME < SHIFT_FROM_TIME THEN SHIFT_FROM_TIME
                 /*and to_date (substr(SHIFT_FROM_TIME,1,8),'YYYYMMDD')-to_date (substr(FROM_TIME,1,8),'YYYYMMDD') >0  
                 THEN
                  SHIFT_FROM_TIME */
               
               when FROM_TIME > SHIFT_FROM_TIME and GMES_CODE_NO = 'NR'
                 and to_date (substr(SHIFT_FROM_TIME,1,8),'YYYYMMDD')-to_date (substr(FROM_TIME,1,8),'YYYYMMDD') < 0
                 THEN
                   to_char(TO_date(FROM_TIME, 'YYYYMMDDHH24MI')- 1,'YYYYMMDDHH24MI')
               ELSE
                FROM_TIME
             END,
             CASE
               WHEN TO_TIME IS NULL
                 THEN
                    SHIFT_TO_TIME
               WHEN TO_TIME > SHIFT_TO_TIME THEN
                SHIFT_TO_TIME
               WHEN TO_TIME < SHIFT_TO_TIME 
                 AND to_date (substr(SHIFT_TO_TIME,1,8),'YYYYMMDD')-to_date (substr(TO_TIME,1,8),'YYYYMMDD') > 0
                 AND ITEM_NO NOT IN ('141441','141442')
                 THEN 
                   to_char(TO_date(TO_TIME, 'YYYYMMDDHH24MI')+ 1,'YYYYMMDDHH24MI')
               ELSE
                TO_TIME
             END,
             QUANTITY,
             UPDATE_DATE,
             UPDATED_BY
        FROM (SELECT HR.EMPID,
                     ar.shift_no,
                     REPLACE(AR.AR_DATE_STR, '/', '') AR_DATE_STR,
                     AR.ITEM_NO,
                     INF.GMES_CODE_NO,
                     TO_CHAR(FROM_TIME, 'YYYYMMDDHH24MI') FROM_TIME,
                     (SELECT TO_CHAR(TO_DATE(AR.AR_DATE_STR, 'YYYY/MM/DD') +
                                     MIN(AR_SHIFT020.BEGIN_DAY_OFFSET),
                                     'YYYYMMDD') ||
                             TO_CHAR(MIN(AR_SHIFT020.FROM_TIME +
                                         AR_SHIFT020.BEGIN_DAY_OFFSET),
                                     'HH24MI')
                        FROM AR_SHIFT020 AR_SHIFT020
                       WHERE SHIFT_NO = AR.SHIFT_NO) SHIFT_FROM_TIME,
                     CASE
                       WHEN FROM_TIME > TO_TIME THEN
                        TO_CHAR(TO_TIME + 1, 'YYYYMMDDHH24MI')
                   
                       ELSE 
                        TO_CHAR(TO_TIME, 'YYYYMMDDHH24MI')
                     END TO_TIME,
                     (SELECT TO_CHAR(TO_DATE(AR.AR_DATE_STR, 'YYYY/MM/DD') +
                                     MAX(AR_SHIFT020.END_DAY_OFFSET),
                                     'YYYYMMDD') ||
                             TO_CHAR(MAX(AR_SHIFT020.TO_TIME +
                                         AR_SHIFT020.END_DAY_OFFSET),
                                     'HH24MI')
                        FROM AR_SHIFT020 AR_SHIFT020
                       WHERE SHIFT_NO = AR.SHIFT_NO) SHIFT_TO_TIME,
                     /*CASE
                       WHEN INF.GMES_CODE_NO IN ('TM', 'DY') THEN
                        DECODE(AR.UNIT, 'HOUR', AR.QUANTITY * 60, AR.QUANTITY)
                       ELSE
                        0
                     END QUANTITY,*/
                     DECODE(AR.UNIT, 'DAY', AR.QUANTITY * 8 * 60,
                                     'HOUR', AR.QUANTITY * 60,
                                     'TIME', AR.QUANTITY * 8 * 60,
                            AR.QUANTITY) QUANTITY,
                     NVL(AR.UPDATE_DATE, AR.CREATE_DATE) UPDATE_DATE,
                     NVL(AR.UPDATED_BY, AR.CREATED_BY) UPDATED_BY
                FROM AR_DETAIL_HTSV        AR,
                     HR_EMPLOYEE           HR,
                     INF_GMES_CODE_MAPPING INF
               WHERE AR.PERSON_ID = HR.PERSON_ID
                 AND AR.ITEM_NO = INF.CHRS_CODE_NO
                 AND AR.ITEM_NO NOT IN
                     --141444, 141445, 141446, 141452, 141439, 141440,14013783,141469, 218126 , 14013791
                     --141439,141440,
                     --2023/12/28 Mr. HIệp yêu cầu nếu không đi làm thì không gửi dữ liệu
                     --2024/01/02 Mr. HIệp lại yêu cầu bỏ
                     (90000295,90000296,90000297,90000298,90000299,90000300,90000301)
                 AND AR.AR_DATE_STR BETWEEN
                     TO_CHAR(SYSDATE - V_OFFSET , 'YYYY/MM/DD') AND
                     TO_CHAR(SYSDATE, 'YYYY/MM/DD')
                 AND AR.ACTIVITY = 1
                 AND HR.EMPID NOT LIKE '111111%'
                 --AND AR.DELETE_FLAG = 1
                 --AND AR.NULL_FLAG = 1
                 );
  
    PR_LOG_INFO('ALL', '同步GMES考勤数据', '执行成功', '');
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      PR_LOG_INFO('ALL',
                  '同步GMES加班数据',
                  '执行失败',
                  SQLCODE || '--ERROR: PKG_JOB_PRO.PR_SYNC_GMES_INFO -- ' ||
                  SQLERRM);
      ROLLBACK;
  END;

  /************************
  同步SERP CODE信息接口数据
  *************************/
  procedure PR_SYNC_CODEINFO_MDG_INFO IS
  BEGIN
    DELETE FROM INF_CODEINFO_OUT_MDG;
    INSERT INTO INF_CODEINFO_OUT_MDG
      (GRPCD,
       CORPCD,
       MAINCD,
       VALIDFROMDT,
       VALIDTODT,
       ADTL_01,
       ADTL_02,
       SPRAS,
       NAME,
       DEL_CD,
       INSERT_UID,
       INSERT_DT,
       UPDATE_UID,
       UPDATE_DT,
       EAI_YN)
       select   DECODE(sg.description,'BGZ','HA211','SCZ','HA211',sg.description) description,
             DECODE(syc.cpny_id, 'HTSV', 'EB07', 'SST', 'EB05'),         
             SY.CODE_NO,
             to_char(syc.create_date, 'YYYYMMDD'),
             '99991231',
             inf.adtl_01,
             '',
             'V',
             get_code_name(sy.code_no, 'vi'),
             'C',
             sy.created_by,
             sy.create_date,
             sy.updated_by,
             sy.update_date,
             'N'
        from sy_code sy, sy_code_param syc ,sy_code sg ,inf_mdg_code_mapping inf
       where sy.code_no = syc.code_no
         and sy.activity = 1
         and syc.cpny_id in ('HTSV')        --, 'HAE'
         and sy.parent_code_no = sg.code_no(+)
         and sy.code_no = inf.maincd(+)
         and sg.code_no in ('14015813',      --办公职职级
                            '14015815',      --生产值职级
                            '14014036',      --职责
                            '400098',        --主要业务
                            '13864')         --员工类型
         /*and sg.description in ('HA110',                           --待提供集团编号
                                'HA200',
                                'HA211',
                                'HA210',
                                'HA240',
                                'HA300',
                                'HJ144')*/
         and (sy.parent_code_no,
              DECODE(syc.cpny_id, 'HTSV', 'EB07', 'SST', 'EB05'), sy.code_no,   
              to_char(syc.create_date, 'YYYYMMDD')) not in
             (select GRPCD, CORPCD, MAINCD, VALIDFROMDT
                from inf_codeinfo_out_mdg);
                
    /*成本中心 */     
   insert into  inf_codeinfo_out_mdg
              (GRPCD,
               CORPCD,
               MAINCD,
               VALIDFROMDT,
               VALIDTODT,
               ADTL_01,
               ADTL_02,
               SPRAS,
               NAME,
               DEL_CD,
               INSERT_UID,
               INSERT_DT,
               UPDATE_UID,
               UPDATE_DT,
               EAI_YN)       
         select 'HA300',                                                  --成本中心code  待确定
                DECODE(org.cpny_id, 'HTSV', 'EB07', 'SST', 'EB05'),       
                org.code_no,
                TO_CHAR(TO_DATE(replace(replace(replace(org.start_date,'.',''),'-',''),'/',''),'DDMMYYYY'),'YYYYMMDD'),
                TO_CHAR(TO_DATE(NVL(replace(replace(replace(org.end_date,'.',''),'-',''),'/',''),31129999),'DDMMYYYY'),'YYYYMMDD'),
                '',
                '',
                'E',
                org.code_eng_name,
                'C',
                org.created_by,
                org.create_date,
                org.updated_by,
                org.update_date,
                'N'
        from ORG_COST_CENTER ORG        
        WHERE ORG.ACTIVITY <> 0 
          AND ORG.CPNY_ID = 'HTSV'
          and ('HA300',                     --成本中心code  待确定      
              DECODE(ORG.cpny_id, 'HTSV', 'EB07', 'SST', 'EB05'), 
              ORG.code_no,   --待提供法人编号
              to_char(ORG.create_date, 'YYYYMMDD')) not in
             (select GRPCD, CORPCD, MAINCD, VALIDFROMDT
                from inf_codeinfo_out_mdg);
        
    /*工作地 */     
   /*insert into  inf_codeinfo_out_mdg
               (GRPCD,
               CORPCD,
               MAINCD,
               VALIDFROMDT,
               VALIDTODT,
               ADTL_01,
               ADTL_02,
               SPRAS,
               NAME,
               DEL_CD,
               INSERT_UID,
               INSERT_DT,
               UPDATE_UID,
               UPDATE_DT,
               EAI_YN)       
         select 'HA300',                                                  --待提供
                DECODE(org.cpny_id, 'TSTO', 'EA02', 'SST', 'EB05'),       --待提供
                org.code_no,
                replace(org.start_date,'.',''),
                replace(org.end_date,'.',''),
                '',
                '',
                '1',
                org.code_name,
                'C',
                org.created_by,
                org.create_date,
                org.updated_by,
                org.update_date,
                'N'
        from ORG_WORK_AREA ORG        
        WHERE ORG.ACTIVITY <> 0 ; */
         
  
    PR_LOG_INFO('ALL', '同步SERP CODE信息数据', '执行成功', '');
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      PR_LOG_INFO('ALL',
                  '同步SERP CODE信息数据',
                  '执行失败',
                  SQLCODE || '--ERROR: PKG_JOB_PRO.PR_SYNC_GMES_INFO -- ' ||
                  SQLERRM);
      ROLLBACK;
    
  END;

  /************************
  同步SERP部门信息接口数据
  *************************/
  procedure PR_SYNC_DEPTINFO_MDG_INFO IS
  BEGIN
    delete from inf_deptcd_out_mdg;
    INSERT INTO inf_deptcd_out_mdg
      (DEPTCD,
       CORPCD,
       COMPCD,
       PDEPTCD,
       CCCD,
       BICD,
       DHEMPID,
       VALIDFROMDT,
       VALIDTODT,
       DEPTPOSNM,
       DEPTLEVEL,
       WKCD,
       SPRAS,
       DEPTNM,
       DEL_CD,
       INSERT_UID,
       INSERT_DT,
       UPDATE_UID,
       UPDATE_DT,
       EAI_YN)
      select de.deptid,
             DECODE(de.cpny_id, 'HTSV', 'EB07', 'SST', 'EB05'),        --待提供法人编号
             'D17',                                                    --待提供公司编号
             de.parent_dept_no,
             de.cost_center,
             ' ',
             decode(hrm.empid,'',' ',hrm.empid),
             to_char(de.date_created, 'YYYYMMDD'),
             DECODE(de.date_ended, '', '99991231',to_char(de.date_ended,'YYYYMMDD')) enddate,
             '',
             de.dept_level,
             '',
             'E',
             DECODE(de.Org_Name_Eng, 'HTSV', 'HVV',de.Org_Name_Eng),
             '',
             de.created_by,
             de.create_date,
             de.updated_by,
             de.update_date,
             'N'
        from HR_DEPARTMENT de ,hr_employee hrm
       where de.manager_emp_id = hrm.person_id(+)
         and de.cpny_id = 'HTSV';
       
       --update inf_deptcd_out_mdg p set p.dhempid = '20100157' where p.dhempid = '30160424';

    COMMIT;
  END;

  /************************
  同步SERP职务职级信息接口数据
  *************************/
  --插入数据
  procedure PR_SYNC_MULTI_INFO_MDG_INFO is
  BEGIN
    delete from inf_empl_multi_out_mdg;
    Insert into inf_empl_multi_out_mdg
      (EMPID,
       ZMDEPT,
       ZCORP_M,
       APPINTFLG,
       MVALFRMDT,
       NAME,
       MVALTODT,
       MVALTOPDT,
       MJOB_DUTY,
       MJOB_GRD)
      select EM.EMPID,
             EM.DEPTNO,
             DECODE(EM.cpny_id, 'HTSV', 'EB07', 'SST', 'EB05'),   --待提供法人编号
             '1',
             to_char(EM.DATE_STARTED, 'YYYYMMDD'),
             EM.LOCAL_NAME,
             '99991231',
             '99991231',
             EM.POSITION_NO,
             EM.POST_GRADE_NO
        from hr_employee EM
       where EM.DEPTNO is NOT NULL 
         and EM.CPNY_ID = 'HTSV';
       
       --update inf_empl_multi_out_mdg p set p.empid = '20100157' where p.empid = '30160424';

         
  END;

  /************************
  同步SERP人员信息接口数据
  *************************/
  -- 插入数据
  procedure PR_SYNC_EMPINFO_MDG_INFO is
  BEGIN
    delete from inf_employee_out_mdg;
    insert into inf_employee_out_mdg
      (EMPID,
       EPID,
       SINGLEID,
       NAME,
       ENGNAME,
       EMPTYPE,
       DEPTCD,
       COMPCD,
       CORPCD,
       KTL_EMP,
       WORKPLC,
       JOBCD,
       JOBDUTYCD,
       JOBGRDCD,
       GJOBCD,
       GJOBDUTYCD,
       GJOBGRDCD,
       LVABSENCE,
       DISPATCH,
       DPSTARTDT,
       DPENDDT,
       ORGDEPTCD,
       ORGCORPCD,
       VALFROMDT,
       VALTODT,
       SEX,
       BSCADDR,
       DTLADDR,
       DTLADDR2,
       PSTLCODE,
       WFREQUIRE,
       HRMANAGE,
       SINGLRQ,
       SOJRNEMP,
       ZPRFLG,
       SRCSYS,
       TRGSYS,
       COUNTRYCD,
       DEL_CD,
       INSERT_UID,
       INSERT_DT,
       UPDATE_UID,
       UPDATE_DT,
       EAI_YN,
       JOBCLASS)   -- 追加员工职位信息
    select   em.empid,
             '' as EPID,
             '' as sing_id,                                        --pe.sing_id, 目前系统没有该字段
             em.local_name,
             em.english_name,
             em.emp_type_code,
             em.deptno,
             'D17' as COMPCD,                                      
             decode(em.cpny_id, 'HTSV', 'EB07', 'SST', 'EB05'),    
             em.cost_center,
             em.work_area,
             em.main_business,
             em.position_no,
             em.post_grade_no,
             '' as GJOBCD, --global编号
             '' as GJOBDUTYCD, --global职责
             '' as GJOBGRDCD, --global职级
             decode(em.emp_office, '15120', 'X'), --LVABSENCE 退休职与否
             decode(em.emp_type_code, '10418', 'X'), --DISPATCH  派遣与否
             decode(em.emp_type_code,
                    '10418',
                    to_char(em.date_started, 'YYYYMMDD')), --DPSTARTDT 驻在员派遣开始日
             decode(em.emp_type_code,
                    '10418',
                    NVL(to_char(em.date_left, 'YYYYMMDD'),'99991231')), --DPENDDT   驻在员派遣结束日
             em.deptno, --ORGDEPTCD 派遣者意愿部门编号
             decode(em.cpny_id, 'HTSV', 'EB07', 'SST', 'EB05'), --ORGCORPCD 派遣者意愿法人编号
             to_char(em.date_started, 'YYYYMMDD'),
             decode(em.date_left ,'','99991231',to_char(em.date_left, 'YYYYMMDD')),
             decode(pe.sexcode, '1325', '2', '1326', '1'),
             nvl(em.work_area, 'Basic Address Empty!!'), --地址
             nvl(em.work_area, 'Empty!!'), --DTLADDR   详细地址1
             '' as DTLADDR2, --详细地址2
             '000000' as PSTLCODE, --PSTLCODE  邮编
             'X' as WFREQUIRE, --正规与否
             'X' as HRMANAGE, -- 人事系统中管理与否
             '',              --decode(pe.exist_single, '14013863', '', '14013862', 'X'),
             decode(em.emp_type_code, '10418', 'X'),
             'X' as ZPRFLG, --无条件以'X'传输
             'G' as SRCSYS, --海外系统
             '' as TRGSYS, --target系统
             '' as COUNTRYCD, --COUNTRYCD
             '' as DEL_CD, --处理状态标记
             em.created_by,
             em.create_date,
             em.updated_by,
             em.update_date,
             'N',
             ''              --(SELECT CODE_ID FROM SY_CODE WHERE CODE_NO = em.job_class)--追加员工职位信息
        from hr_employee em, hr_personal_info pe 
       where em.person_id = pe.person_id
       and em.empid not like '111111%'
       and em.cpny_id = 'HTSV'
       and (em.empid like '43%' or em.empid like '3017%')           --只插入越南本地员工信息,不包含韩国人员
    --   and em.empid <> '30160561'
       and (em.date_left >= ADD_MONTHS(SYSDATE,-1) or em.date_left is null or em.empid in ('43190897','43190824','43180241','43181346','43170056','43190473','43190928','43180457','43190898','43170088'));
    --   and em.empid not in (select empid from inf_employee_out_mdg);
    
    
    --update inf_employee_out_mdg p set p.empid = '20100157' 
    --       where p.empid = '30160424';
           
    --update inf_employee_out_mdg p set p.empid = '20100151' 
    --       where p.empid = '30160305';
    
    COMMIT;
  
  END;

  /************************
  SOFTCAMP接口数据生成
  *************************/
  /*PROCEDURE PR_SYNC_SOFTCAMP_INFO IS
  BEGIN
  
    --组织信息
    DELETE FROM INF_SOFTCAMP_GROUP_INFO;
    
    INSERT INTO INF_SOFTCAMP_GROUP_INFO
      (CPNY_ID, DEPTNO, DEPTNAME, UPDEPTNO, MANAGER_ID, MANAGER_NAME)
      SELECT DECODE(HRD.CPNY_ID, 'TSTO', 'EA02', 'EB05'),
             DECODE(HRD.DEPTNO,'D11EQ000','D11EC070','D11AR000','D11EC1Y0',HRD.DEPTNO),--2016.01.21 D11AA0D0 SST变更为D11EC1Y0
             GET_DEPT_NAME(HRD.DEPTNO, 'zh'),
             DECODE(HRD.PARENT_DEPT_NO,'D11EQ000','D11EC070','D11AR000','D11EC1Y0',HRD.PARENT_DEPT_NO),--2016.01.21 D11AA0D0 SST变更为D11EC1Y0
             HR.EMPID,
             HR.LOCAL_NAME
        FROM HR_DEPARTMENT HRD, HR_EMPLOYEE HR
       WHERE HRD.MANAGER_EMP_ID = HR.PERSON_ID(+)
         AND HRD.ACTIVITY = 1;
  
    --兼职信息
    DELETE FROM INF_SOFTCAMP_OTHERJOB_INFO;
    
    INSERT INTO INF_SOFTCAMP_OTHERJOB_INFO
      (TARGET_DEPTNO, EMPID, GRADE_NO)
      SELECT DECODE(HRD.DEPTNO,'D11EQ000','D11EC070','D11AR000','D11EC1Y0',HRD.DEPTNO),--2016.01.21 D11AA0D0 SST变更为D11EC1Y0
             HR.EMPID, HR.POST_GRADE_NO
        FROM HR_DEPARTMENT HRD, HR_EMPLOYEE HR
       WHERE HRD.MANAGER_EMP_ID = HR.PERSON_ID(+)
         AND HRD.ACTIVITY = 1
         AND HRD.IS_PART_TIME = 1;
  
    --人员信息
    DELETE FROM INF_SOFTCAMP_USER_INFO;
    
    INSERT INTO INF_SOFTCAMP_USER_INFO
      (EMPID,
       LOCAL_NAME,
       DEPTNO,
       GRADE_NO,
       GRADE_NAME,
       STARTDATE,
       ENDDATE,
       STATUS_CODE,
       EMP_OFFICE,
       MAIN_BUSINESS)
      SELECT HR.EMPID,
             HR.LOCAL_NAME,
             DECODE(HR.DEPTNO,'D11EQ000','D11EC070','D11AR000','D11EC1Y0',HR.DEPTNO),--2016.01.21 D11AA0D0 SST变更为D11EC1Y0
             HR.POST_GRADE_NO,
             GET_GLOBAL_NAME(HR.POST_GRADE_NO, 'zh') ,
             HR.DATE_STARTED,
             TO_DATE('9999/12/31', 'YYYY/MM/DD'),
             GET_GLOBAL_NAME(HR.EMP_OFFICE, 'zh'),
             GET_GLOBAL_NAME(HR.EMP_TYPE_CODE, 'zh'),
             GET_GLOBAL_NAME(HR.MAIN_BUSINESS, 'zh')
        FROM HR_EMPLOYEE HR
       WHERE EMP_OFFICE <> '15120'
       and     GET_GLOBAL_NAME(HR.POST_GRADE_NO, 'zh') not like 'P1%'
       and     GET_GLOBAL_NAME(HR.POST_GRADE_NO, 'zh') not like 'P2%';
    COMMIT;
  END;*/
  
     
  /************************
  SMS接口数据生成
  *************************/
  /*PROCEDURE PR_SYNC_SMS_INFO IS
  BEGIN
    INSERT INTO SY_EMAIL
    (seq            ,
     email            ,
     email_title      ,
     email_content    ,
     send_flag        ,
     activity         ,
     create_date      ,
     created_by       ,
     mail_login_empid
     )
     SELECT SY_EMAIL_seq.nextval,
            t.email,
            t.email_title,
            t.email_content,
            t.send_flag,
            t.activity,
            t.create_date,
            t.created_by,
            '30090015'
       FROM AP_BANK_CONN@AP_BANK_DBL T
       where t.inf_flag is null;   
     commit;  
       
    update AP_BANK_CONN@AP_BANK_DBL C
    set c.inf_flag = 'Y'
    where c.inf_flag is null;
    
   
    commit;
    
    END;*/
  

END PKG_INF_PRO;
/

