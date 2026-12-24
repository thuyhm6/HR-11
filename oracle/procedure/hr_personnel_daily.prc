create or replace procedure HR_PERSONNEL_DAILY(IN_AUTO       IN VARCHAR2,
                                               IN_DATE       IN VARCHAR2,
                                               IN_CPNY_ID    IN VARCHAR2,
                                               IN_UPDATED_BY IN VARCHAR2,
                                               IN_LANGUAGE   IN VARCHAR2) is
  /******************************************************************************
     NAME    :    -- HR_PERSONNEL_DAILY
     PURPOSE :    -- 每日十点可自动生成人员日报-或者手动生成
     OUTPUT  :    -- 失败原因
     Author     
     -----------------------------------------------------------------------
     LT  2015-11-28   initial
  ******************************************************************************/

  V_count_no VARCHAR2(5);

begin
  --序号
  SELECT HR_COUNT_PERSON_seq.Nextval INTO V_count_no FROM dual;
  --先删除今日的日报
  update hr_count_person hcp
     set hcp.activity = 0
   where to_char(hcp.create_date, 'yyyymmdd') = IN_DATE
     AND HCP.CPNY_ID = IN_CPNY_ID;

  --生成今日的人员日报

  INSERT INTO hr_count_person hcp
    (hcp.activity,
     hcp.COUNT_NO,
     hcp.parent_dept_name,
     hcp.dept_name,
     hcp.DEPTNO,
     hcp.GROUP_FLAG, 
     ORDER_NOS,
     
     hcp.YESTERDAY_CNT,
     hcp.TODAY_CNT,
     hcp.ZZY_CNT, --驻在员
     hcp.level1_CNT, --职级统计
     hcp.level2_CNT,
     hcp.level3_CNT,
     hcp.level4_CNT,
     hcp.level5_CNT,
     hcp.level6_CNT,
     hcp.level7_CNT,
     hcp.PA_CNT,
     hcp.PT_CNT,
     hcp.ZJ_CNT,
     hcp.SHX_CNT, --实习 
     hcp.NW_CNT, --劳务 
     hcp.BJ_CNT, --病假
     hcp.DB_CNT, --大病
     hcp.SHJ_CNT, --事假
     hcp.KG_CNT, --旷工
     hcp.CHD_CNT, --迟到
     hcp.HS_CNT, --婚丧
     hcp.CHJ_CNT, --产假
     hcp.BR_CNT, --哺乳
     hcp.TG_CNT, --停工
     hcp.CHC_CNT, --出差
     hcp.NJ_CNT, --年假
     hcp.JY_CNT, --教育
     hcp.GS_CNT, --工伤
     hcp.DX_CNT, --倒休
     hcp.QT_CNT, --其他     
     hcp.KQ_CNT,
     hcp.NOW_CNT, --现在人员
     hcp.CHQ_RATE,
     
     HCP.IS_AUTO,
     HCP.CREATE_DATE,
     HCP.CPNY_ID,
     HCP.CREATED_BY)
  
    SELECT 1,
           V_count_no,
           V.parent_dept_name,
           CASE WHEN V.dept_name='TSTO' THEN '总经理'
             WHEN V.dept_name LIKE '%Group%' THEN  V.dept_name||'长' 
               ELSE V.dept_name
               end  dept_name,
           V.DEPTNO,
        DECODE(V.GROUP_FLAG,'D11EQ010','',V.GROUP_FLAG) GROUP_FLAG,
         
            /*  case when GROUP_FLAG='D11EQ020' or deptno='D11EQ020'  then 
                     
                      V.ORDER_NOS+300
                    when GROUP_FLAG='D11EQ070' or deptno='D11EQ070'  then 
                     
                      V.ORDER_NOS+400
                      
                      WHEN V.DEPTNO='D11EQ1J0' then  
                        V.ORDER_NOS+4
                      WHEN V.DEPTNO='D11EQ0E0' then   
                        V.ORDER_NOS+2
                    ELSE    V.ORDER_NOS
                      END*/   ORDER_NOS  ,
           sum(YESTERDAY_CNT) YESTERDAY_CNT,
           sum(TODAY_CNT) TODAY_CNT,
           sum(ZZY_CNT) ZZY_CNT, --驻在员
           sum(level1_CNT) level1_CNT, --职级统计
           sum(level2_CNT) level2_CNT,
           sum(level3_CNT) level3_CNT,
           sum(level4_CNT) level4_CNT,
           sum(level5_CNT) level5_CNT,
           sum(level6_CNT) level6_CNT,
           sum(level7_CNT) level7_CNT,
           sum(PA_CNT) PA_CNT,
           sum(PT_CNT) PT_CNT,
           sum(level1_CNT + level2_CNT + level3_CNT + level4_CNT +
               level5_CNT + level6_CNT + level7_CNT + PA_CNT + PT_CNT) ZJ_CNT,
           sum(SHX_CNT) SHX_CNT, --实习 
           sum(NW_CNT) NW_CNT, --劳务 
           sum(BJ_CNT) BJ_CNT, --病假
           sum(DB_CNT) DB_CNT, --大病
           sum(SHJ_CNT) SHJ_CNT, --事假
           sum(KG_CNT) KG_CNT, --旷工
           sum(CHD_CNT) CHD_CNT, --迟到
           sum(HS_CNT) HS_CNT, --婚丧
           sum(CHJ_CNT) CHJ_CNT, --产假
           sum(BR_CNT) BR_CNT, --哺乳
           sum(TG_CNT) TG_CNT, --停工
           sum(CHC_CNT) CHC_CNT, --出差
           sum(NJ_CNT) NJ_CNT, --年假
           sum(JY_CNT) JY_CNT, --教育
           sum(GS_CNT) GS_CNT, --工伤
           sum(DX_CNT) DX_CNT, --倒休
           sum(QT_CNT) QT_CNT, --其他     
           sum(BJ_CNT + DB_CNT + SHJ_CNT + KG_CNT + CHD_CNT + HS_CNT +
               CHJ_CNT + BR_CNT + TG_CNT + CHC_CNT + NJ_CNT + JY_CNT +
               GS_CNT + DX_CNT + QT_CNT) KQ_CNT,
           sum(TODAY_CNT - (BJ_CNT + DB_CNT + SHJ_CNT + KG_CNT + CHD_CNT +
               HS_CNT + CHJ_CNT + BR_CNT + TG_CNT + CHC_CNT +
               NJ_CNT + JY_CNT + GS_CNT + DX_CNT + QT_CNT)) NOW_CNT, --现在人员
           round(sum(TODAY_CNT -
                     (BJ_CNT + DB_CNT + SHJ_CNT + KG_CNT + CHD_CNT + HS_CNT +
                     CHJ_CNT + BR_CNT + TG_CNT + CHC_CNT + NJ_CNT + JY_CNT +
                     GS_CNT + DX_CNT + QT_CNT)) / case
                   when sum(TODAY_CNT) = 0 then
                    1
                   else
                    sum(TODAY_CNT)
                 end,
                 3) * 100 CHQ_RATE,
           IN_AUTO,
           TO_DATE(IN_DATE, 'YYYY/MM/DD'),
           IN_CPNY_ID,
           IN_UPDATED_BY
      FROM (SELECT parent_dept_name,
                   
                    dept_name,
                   deptno,
                   dept_level,
                   GROUP_FLAG,
                   ORDER_NOS,
                   COUNT(*) YESTERDAY_CNT,
                   0 TODAY_CNT,
                   0 ZZY_CNT, --驻在员
                   0 level1_CNT, --职级统计
                   0 level2_CNT,
                   0 level3_CNT,
                   0 level4_CNT,
                   0 level5_CNT,
                   0 level6_CNT,
                   0 level7_CNT,
                   0 PA_CNT,
                   0 PT_CNT,
                   
                   0 SHX_CNT, --实习 
                   0 NW_CNT, --劳务 
                   0 BJ_CNT, --病假
                   0 DB_CNT, --大病
                   0 SHJ_CNT, --事假
                   0 KG_CNT, --旷工
                   0 CHD_CNT, --迟到
                   0 HS_CNT, --婚丧
                   0 CHJ_CNT, --产假
                   0 BR_CNT, --哺乳
                   0 TG_CNT, --停工
                   0 CHC_CNT, --出差
                   0 NJ_CNT, --年假
                   0 JY_CNT, --教育
                   0 GS_CNT, --工伤
                   0 DX_CNT, --倒休
                   0 QT_CNT --其他                                       
            
              from (SELECT HE.EMPID,
                           HE.LOCAL_NAME,
                           HE.PERSON_ID,
                           HE.EMP_TYPE_CODE,
                           he.post_grade_no, --职级  
                           get_global_name(HE.post_grade_no, IN_LANGUAGE) post_grade,
                           get_global_name(HE.EMP_TYPE_CODE, IN_LANGUAGE) EMP_TYPE,
                           HE.DEPTNO,
                           hd.dept_level,
                           HD.ORG_NAME_LOCAL DEPT_NAME,
                           hdn.org_name_local parent_dept_name,
                           hd.ORDER_NOS,
                           (select TT.deptno
                              FROM hr_department TT　
                             WHERE TT.CPNY_ID = IN_CPNY_ID
                               and tt.DEPT_LEVEL = 2
                               and rownum = 1
                             START WITH TT.DEPTNO = HE.DEPTNO
                            CONNECT BY PRIOR TT.PARENT_DEPT_NO = TT.DEPTNO 　) GROUP_FLAG
                    
                      FROM HR_EMPLOYEE HE,
                           (SELECT hd1.*, ROWNUM ORDER_NOS
                              FROM HR_DEPARTMENT hd1
                             WHERE hd1.CPNY_ID = IN_CPNY_ID
                             START WITH hd1.PARENT_DEPT_NO = '0'
                            CONNECT BY PRIOR hd1.DEPTNO = hd1.PARENT_DEPT_NO
                             ORDER SIBLINGS BY hd1.ORDER_NO) HD,
                           HR_DEPARTMENT HDN
                     WHERE HE.CPNY_ID = IN_CPNY_ID
                       AND HE.DEPTNO = HD.DEPTNO
                       AND TO_CHAR(HE.DATE_STARTED, 'YYYY/MM/DD') <=
                           TO_CHAR(TO_DATE(IN_DATE,'YYYY/MM/DD')-1,'YYYY/MM/DD')
                       AND (HE.DATE_LEFT IS NULL OR
                           TO_CHAR(HE.DATE_LEFT, 'YYYY/MM/DD') >
                           TO_CHAR(TO_DATE(IN_DATE,'YYYY/MM/DD')-1,'YYYY/MM/DD'))
                       AND HE.EMPID NOT LIKE '111111%'
                          
                       and hd.parent_dept_no = hdn.deptno(+)
                    
                     group by HE.EMPID,
                              HE.LOCAL_NAME,
                              HE.PERSON_ID,
                              HE.EMP_TYPE_CODE,
                              he.post_grade_no,
                              HE.post_grade_no,
                              HE.EMP_TYPE_CODE,
                              HE.DEPTNO,
                              HD.DEPT_LEVEL,
                              HD.ORG_NAME_LOCAL,
                              hdn.org_name_local,
                              HD.ORDER_NOS) tt
             group by parent_dept_name,
                      deptno,
                      ORDER_NOS,
                      dept_name,
                      dept_level,
                      GROUP_FLAG
            
            union all
            
            SELECT parent_dept_name,
                   
                   dept_name,
                   deptno,
                   dept_level,
                   GROUP_FLAG,
                   ORDER_NOS,
                   0 YESTERDAY_CNT,
                   COUNT(*) TODAY_CNT,
                   COUNT(CASE nvl(EMP_TYPE_CODE, 'NO')
                           WHEN '10418' THEN
                            '1'
                           ELSE
                            NULL
                         END) ZZY_CNT, --驻在员
                   COUNT(CASE nvl(POST_GRADE_NO, 'NO')
                           WHEN '400014' THEN
                            '1'
                           WHEN '400026' THEN
                            '1'
                           WHEN '400038' THEN
                            '1'
                           WHEN '400050' THEN
                            '1'
                           ELSE
                            NULL
                         END) level1_CNT, --职级统计
                   COUNT(CASE nvl(POST_GRADE_NO, 'NO')
                           WHEN '400013' THEN
                            '1'
                           WHEN '400025' THEN
                            '1'
                           WHEN '400037' THEN
                            '1'
                           WHEN '400049' THEN
                            '1'
                           ELSE
                            NULL
                         END) level2_CNT,
                   COUNT(CASE nvl(POST_GRADE_NO, 'NO')
                           WHEN '400011' THEN
                            '1'
                           WHEN '400012' THEN
                            '1'
                           WHEN '400023' THEN
                            '1'
                           WHEN '400024' THEN
                            '1'
                           WHEN '400035' THEN
                            '1'
                           WHEN '400036' THEN
                            '1'
                           WHEN '400047' THEN
                            '1'
                           WHEN '400048' THEN
                            '1'
                           ELSE
                            NULL
                         END) level3_CNT,
                   COUNT(CASE nvl(POST_GRADE_NO, 'NO')
                           WHEN '400009' THEN
                            '1'
                           WHEN '400010' THEN
                            '1'
                           WHEN '400021' THEN
                            '1'
                           WHEN '400022' THEN
                            '1'
                           WHEN '400033' THEN
                            '1'
                           WHEN '400034' THEN
                            '1'
                           WHEN '400045' THEN
                            '1'
                           WHEN '400046' THEN
                            '1'
                           ELSE
                            NULL
                         END) level4_CNT,
                   COUNT(CASE nvl(POST_GRADE_NO, 'NO')
                         
                           WHEN '400007' THEN
                            '1'
                           WHEN '400008' THEN
                            '1'
                           WHEN '400019' THEN
                            '1'
                           WHEN '400020' THEN
                            '1'
                           WHEN '400031' THEN
                            '1'
                           WHEN '400032' THEN
                            '1'
                           WHEN '400043' THEN
                            '1'
                           WHEN '400044' THEN
                            '1'
                           ELSE
                            NULL
                         END) level5_CNT,
                   COUNT(CASE nvl(POST_GRADE_NO, 'NO')
                           WHEN '400017' THEN
                            '1'
                           WHEN '400006' THEN
                            '1'
                           WHEN '400018' THEN
                            '1'
                           WHEN '400029' THEN
                            '1'
                           WHEN '400030' THEN
                            '1'
                           WHEN '400041' THEN
                            '1'
                           WHEN '400042' THEN
                            '1'
                           ELSE
                            NULL
                         END) level6_CNT,
                   COUNT(CASE nvl(POST_GRADE_NO, 'NO')
                           WHEN '400003' THEN
                            '1'
                           WHEN '400004' THEN
                            '1'
                           WHEN '400005' THEN
                            '1'
                         
                           WHEN '400015' THEN
                            '1'
                           WHEN '400016' THEN
                            '1'
                           WHEN '400027' THEN
                            '1'
                           WHEN '400028' THEN
                            '1'
                           WHEN '400039' THEN
                            '1'
                           WHEN '400040' THEN
                            '1'
                           ELSE
                            NULL
                         END) level7_CNT,
                   COUNT(CASE nvl(POST_GRADE_NO, 'NO')
                           WHEN '400071' THEN
                            '1'
                           WHEN '400081' THEN
                            '1'
                           WHEN '400072' THEN
                            '1'
                           WHEN '400082' THEN
                            '1'
                           WHEN '400073' THEN
                            '1'
                           WHEN '400083' THEN
                            '1'
                           WHEN '400074' THEN
                            '1'
                           WHEN '400084' THEN
                            '1'
                           WHEN '400075' THEN
                            '1'
                           WHEN '400085' THEN
                            '1'
                           WHEN '400076' THEN
                            '1'
                           WHEN '400086' THEN
                            '1'
                           WHEN '400077' THEN
                            '1'
                           WHEN '400087' THEN
                            '1'
                           WHEN '400078' THEN
                            '1'
                           WHEN '400088' THEN
                            '1'
                           WHEN '400079' THEN
                            '1'
                           WHEN '400089' THEN
                            '1'
                           WHEN '400080' THEN
                            '1'
                           WHEN '400090' THEN
                            '1'
                           ELSE
                            NULL
                         END) PA_CNT,
                   COUNT(CASE nvl(POST_GRADE_NO, 'NO')
                           WHEN '400051' THEN
                            '1'
                           WHEN '400061' THEN
                            '1'
                           WHEN '400052' THEN
                            '1'
                           WHEN '400062' THEN
                            '1'
                           WHEN '400053' THEN
                            '1'
                           WHEN '400063' THEN
                            '1'
                           WHEN '400054' THEN
                            '1'
                           WHEN '400064' THEN
                            '1'
                           WHEN '400055' THEN
                            '1'
                           WHEN '400065' THEN
                            '1'
                           WHEN '400056' THEN
                            '1'
                           WHEN '400066' THEN
                            '1'
                           WHEN '400057' THEN
                            '1'
                           WHEN '400067' THEN
                            '1'
                           WHEN '400058' THEN
                            '1'
                           WHEN '400068' THEN
                            '1'
                           WHEN '400059' THEN
                            '1'
                           WHEN '400069' THEN
                            '1'
                           WHEN '400060' THEN
                            '1'
                           WHEN '400070' THEN
                            '1'
                           ELSE
                            NULL
                         END) PT_CNT,
                   
                   COUNT(CASE nvl(EMP_TYPE_CODE, 'NO')
                           WHEN '10416' THEN
                            '1'
                           ELSE
                            NULL
                         END) SHX_CNT, --实习 
                   COUNT(CASE nvl(EMP_TYPE_CODE, 'NO')
                           WHEN '10414' THEN
                            '1'
                           ELSE
                            NULL
                         END) NW_CNT, --劳务 
                   0 BJ_CNT, --病假
                   0 DB_CNT, --大病
                   0 SHJ_CNT, --事假
                   0 KG_CNT, --旷工
                   0 CHD_CNT, --迟到
                   0 HS_CNT, --婚丧
                   0 CHJ_CNT, --产假
                   0 BR_CNT, --哺乳
                   0 TG_CNT, --停工
                   0 CHC_CNT, --出差
                   0 NJ_CNT, --年假
                   0 JY_CNT, --教育
                   0 GS_CNT, --工伤
                   0 DX_CNT, --倒休
                   0 QT_CNT --其他                                       
            
              from (SELECT HE.EMPID,
                           HE.LOCAL_NAME,
                           HE.PERSON_ID,
                           HE.EMP_TYPE_CODE,
                           he.post_grade_no, --职级  
                           get_global_name(HE.post_grade_no, IN_LANGUAGE) post_grade,
                           get_global_name(HE.EMP_TYPE_CODE, IN_LANGUAGE) EMP_TYPE,
                           HE.DEPTNO,
                           hd.dept_level,
                           HD.ORG_NAME_LOCAL DEPT_NAME,
                           hdn.org_name_local parent_dept_name,
                           hd.ORDER_NOS,
                           (select TT.deptno
                              FROM hr_department TT　
                             WHERE TT.CPNY_ID = IN_CPNY_ID
                               and tt.DEPT_LEVEL = 2
                               and rownum = 1
                             START WITH TT.DEPTNO = HE.DEPTNO
                            CONNECT BY PRIOR TT.PARENT_DEPT_NO = TT.DEPTNO 　) GROUP_FLAG
                    
                      FROM HR_EMPLOYEE HE,
                           (SELECT hd1.*, ROWNUM ORDER_NOS
                              FROM HR_DEPARTMENT hd1
                             WHERE hd1.CPNY_ID = IN_CPNY_ID
                             START WITH hd1.PARENT_DEPT_NO = '0'
                            CONNECT BY PRIOR hd1.DEPTNO = hd1.PARENT_DEPT_NO
                             ORDER SIBLINGS BY hd1.ORDER_NO) HD,
                           HR_DEPARTMENT HDN
                     WHERE HE.CPNY_ID = IN_CPNY_ID
                       AND HE.DEPTNO = HD.DEPTNO
                       AND TO_CHAR(HE.DATE_STARTED, 'YYYY/MM/DD') <=
                           TO_CHAR(TO_DATE(IN_DATE,'YYYY/MM/DD'),'YYYY/MM/DD')
                       AND (HE.DATE_LEFT IS NULL OR
                           TO_CHAR(HE.DATE_LEFT, 'YYYY/MM/DD') >
                           TO_CHAR(TO_DATE(IN_DATE,'YYYY/MM/DD'),'YYYY/MM/DD'))
                       AND HE.EMPID NOT LIKE '111111%'
                          
                       and hd.parent_dept_no = hdn.deptno(+)
                    
                     group by HE.EMPID,
                              HE.LOCAL_NAME,
                              HE.PERSON_ID,
                              HE.EMP_TYPE_CODE,
                              he.post_grade_no,
                              HE.post_grade_no,
                              HE.EMP_TYPE_CODE,
                              HE.DEPTNO,
                              HD.DEPT_LEVEL,
                              HD.ORG_NAME_LOCAL,
                              hdn.org_name_local,
                              HD.ORDER_NOS) tt
             group by parent_dept_name,
                      deptno,
                      ORDER_NOS,
                      dept_name,
                      dept_level,
                      GROUP_FLAG
                      
                      UNION ALL 
            SELECT parent_dept_name,
                   dept_name,
                   deptno,
                   dept_level,
                   GROUP_FLAG,
                   ORDER_NOS,
                   0 YESTERDAY_CNT,
                   0 TODAY_CNT,
                   0 ZZY_CNT, --驻在员
                   0 level1_CNT, --职级统计
                   0 level2_CNT,
                   0 level3_CNT,
                   0 level4_CNT,
                   0 level5_CNT,
                   0 level6_CNT,
                   0 level7_CNT,
                   0 PA_CNT,
                   0 PT_CNT,
                   
                   0 SHX_CNT, --实习 
                   0 NW_CNT, --劳务 
                  
                   COUNT(CASE nvl(ITEM_NO, 'NO')
                           WHEN '141464' THEN
                            '1'
                           ELSE
                            NULL
                         END) BJ_CNT, --病假
                   COUNT(CASE nvl(ITEM_NO, 'NO')
                           WHEN '14013784' THEN
                            '1'
                           ELSE
                            NULL
                         END) DB_CNT, --大病
                   COUNT(CASE nvl(ITEM_NO, 'NO')
                           WHEN '141454' THEN
                            '1'
                           ELSE
                            NULL
                         END) SHJ_CNT, --事假
                   COUNT(CASE nvl(ITEM_NO, 'NO')
                           WHEN '141443' THEN
                            '1'
                           ELSE
                            NULL
                         END) KG_CNT, --旷工
                   COUNT(CASE nvl(ITEM_NO, 'NO')
                           WHEN '141441' THEN
                            '1'
                           ELSE
                            NULL
                         END) CHD_CNT, --迟到
                   COUNT(CASE nvl(ITEM_NO, 'NO')
                           WHEN '141458' THEN
                            '1'
                           WHEN '141459' THEN
                            '1'
                           ELSE
                            NULL
                         END) HS_CNT, --婚丧
                   COUNT(CASE nvl(ITEM_NO, 'NO')
                           WHEN '141461' THEN
                            '1'
                           WHEN '141463' THEN
                            '1'
                           ELSE
                            NULL
                         END) CHJ_CNT, --产假
                   COUNT(CASE nvl(ITEM_NO, 'NO')
                           WHEN '14013809' THEN
                            '1'
                           
                           ELSE
                            NULL
                         END) BR_CNT, --护理
                   COUNT(CASE nvl(ITEM_NO, 'NO')
                           WHEN '14013790' THEN
                            '1'
                           ELSE
                            NULL
                         END) TG_CNT, --停工
                   COUNT(CASE nvl(ITEM_NO, 'NO')
                           WHEN '141469' THEN
                            '1'
                           ELSE
                            NULL
                         END) CHC_CNT, --出差
                   COUNT(CASE nvl(ITEM_NO, 'NO')
                           WHEN '141456' THEN
                            '1'
                           ELSE
                            NULL
                         END) NJ_CNT, --年假
                   COUNT(CASE nvl(ITEM_NO, 'NO')
                           WHEN '218126' THEN
                            '1'
                           WHEN '14013791' THEN
                            '1'
                           ELSE
                            NULL
                         END) JY_CNT, --教育
                   COUNT(CASE nvl(ITEM_NO, 'NO')
                           WHEN '141465' THEN
                            '1'
                          
                           ELSE
                            NULL
                         END) GS_CNT, --工伤
                   COUNT(CASE nvl(ITEM_NO, 'NO')
                           WHEN '14013845' THEN
                            '1'
                           ELSE
                            NULL
                         END) DX_CNT, --倒休
                   COUNT(CASE nvl(ITEM_NO, 'NO')
                           WHEN '218125' THEN
                            '1'
                           WHEN '14013788' THEN
                            '1'
                           WHEN '141460' THEN
                            '1'
                           WHEN '14013789' THEN
                            '1'
                           WHEN '14013792' THEN
                            '1'
                             WHEN '14013785' THEN
                            '1'
                           ELSE
                            NULL
                         END) QT_CNT --其他                                       
            
              from (SELECT HE.EMPID,
                           HE.LOCAL_NAME,
                           HE.PERSON_ID,
                           HE.EMP_TYPE_CODE,
                           he.post_grade_no, --职级 要取考勤表里的
                           get_global_name(HE.post_grade_no, IN_LANGUAGE) post_grade,
                           get_global_name(HE.EMP_TYPE_CODE, IN_LANGUAGE) EMP_TYPE,
                           HE.DEPTNO,
                           hd.dept_level,
                           HD.ORG_NAME_LOCAL DEPT_NAME,
                           hdn.org_name_local parent_dept_name,
                           HD.ORDER_NOS,
                           (select TT.deptno
                              FROM hr_department TT　
                             WHERE TT.CPNY_ID = IN_CPNY_ID
                               and tt.DEPT_LEVEL = 2
                               and rownum = 1
                             START WITH TT.DEPTNO = HE.DEPTNO
                            CONNECT BY PRIOR TT.PARENT_DEPT_NO = TT.DEPTNO 　) GROUP_FLAG,
                           max(ar.item_no) item_no
                      FROM HR_EMPLOYEE HE,
                           AR_DETAIL_TSTO_APPLY AR,
                           (SELECT hd1.*, ROWNUM ORDER_NOS
                              FROM HR_DEPARTMENT hd1
                             WHERE hd1.CPNY_ID = IN_CPNY_ID
                             START WITH hd1.PARENT_DEPT_NO = '0'
                            CONNECT BY PRIOR hd1.DEPTNO = hd1.PARENT_DEPT_NO
                             ORDER SIBLINGS BY hd1.ORDER_NO) HD,
                           HR_DEPARTMENT HDN
                     WHERE HE.PERSON_ID = AR.PERSON_ID(+)
                       and HE.CPNY_ID = IN_CPNY_ID
                       and ar.dept_no = HD.DEPTNO(+)
                       and hd.parent_dept_no = hdn.deptno(+)
                       and ar.item_no not in ('141444', '141445', '141446')
                          
                       and ar.delete_flag = 1
                       and ar.null_flag = 1
                          
                       and ar.ar_date_str =
                           to_char(to_date(IN_DATE, 'yyyy/mm/dd'),
                                   'yyyy/mm/dd')
                     group by HE.EMPID,
                              HE.LOCAL_NAME,
                              HE.PERSON_ID,
                              HE.EMP_TYPE_CODE,
                              he.post_grade_no,
                              HE.post_grade_no,
                              HE.EMP_TYPE_CODE,
                              HE.DEPTNO,
                              HD.DEPT_LEVEL,
                              HD.ORG_NAME_LOCAL,
                              hdn.org_name_local,
                              HD.ORDER_NOS
                    
                    ) tt
             group by parent_dept_name,
                      dept_name,
                      ORDER_NOS,
                      deptno,
                      dept_level,
                      GROUP_FLAG
            UNION ALL
            SELECT get_dept_name(HD.PARENT_DEPT_NO, IN_LANGUAGE) parent_dept_name,
                   
                   HD.ORG_NAME_LOCAL DEPT_NAME,
                   HD.deptno,
                   HD.DEPT_LEVEL,
                   (select TT.deptno
                      FROM hr_department TT　
                     WHERE TT.CPNY_ID = IN_CPNY_ID
                       and tt.DEPT_LEVEL = 2
                       and rownum = 1
                     START WITH TT.DEPTNO = HD.DEPTNO
                    CONNECT BY PRIOR TT.PARENT_DEPT_NO = TT.DEPTNO 　) GROUP_FLAG,
                   HD.ORDER_NOS ORDERNO,
                   0 YESTERDAY_CNT,
                   0 TODAY_CNT,
                   0 ZZY_CNT, --驻在员
                   0 level1_CNT, --职级统计
                   0 level2_CNT,
                   0 level3_CNT,
                   0 level4_CNT,
                   0 level5_CNT,
                   0 level6_CNT,
                   0 level7_CNT,
                   0 PA_CNT,
                   0 PT_CNT,
                   
                   0 SHX_CNT, --实习 
                   0 NW_CNT, --劳务 
                   0 BJ_CNT, --病假
                   0 DB_CNT, --大病
                   0 SHJ_CNT, --事假
                   0 KG_CNT, --旷工
                   0 CHD_CNT, --迟到
                   0 HS_CNT, --婚丧
                   0 CHJ_CNT, --产假
                   0 BR_CNT, --哺乳
                   0 TG_CNT, --停工
                   0 CHC_CNT, --出差
                   0 NJ_CNT, --年假
                   0 JY_CNT, --教育
                   0 GS_CNT, --工伤
                   0 DX_CNT, --倒休
                   0 QT_CNT --其他   
              FROM (SELECT hd1.*, ROWNUM ORDER_NOS
                      FROM HR_DEPARTMENT hd1
                     WHERE hd1.CPNY_ID = IN_CPNY_ID
                     START WITH hd1.PARENT_DEPT_NO = '0'
                    CONNECT BY PRIOR hd1.DEPTNO = hd1.PARENT_DEPT_NO
                     ORDER SIBLINGS BY hd1.ORDER_NO) HD
             WHERE HD.CPNY_ID = IN_CPNY_ID
            
            ) V
     group by V.parent_dept_name,
              V.dept_name,
              V.GROUP_FLAG,
              V.DEPTNO,
              ORDER_NOS
    
     ORDER BY V.ORDER_NOS;

  COMMIT;

end HR_Personnel_daily;
/

