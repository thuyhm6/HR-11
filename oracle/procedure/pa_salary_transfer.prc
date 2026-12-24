CREATE OR REPLACE PROCEDURE "PA_SALARY_TRANSFER" (V_PA_MONTH_STR  VARCHAR2,
                                               V_SUPERVISOR_NO VARCHAR2,
                                               V_CPNY_ID       VARCHAR2,
                                               V_OBJECT        VARCHAR2,
                                               P_JOB_FLAG      VARCHAR2,
                                               IN_DEPTNO       VARCHAR2, --部门/大区
                                               V_OUTPUT_STR    OUT VARCHAR2)
  AUTHID CURRENT_USER IS
  ---工资确认页面调用的存储
   ---by:wangqiang
  TYPE ref_cursor_type IS REF CURSOR; --定义一个动态游标
  str1        NUMBER;
  str2        NUMBER;
  str3        NUMBER;
  str4        VARCHAR2(3000);
  str5        VARCHAR2(3000);
  str6        VARCHAR2(3000);
  STR         VARCHAR2(3000);
  IS_NO_TRANSFER   NUMBER := 0; --预提是否已经传送
  IS_PA_LOCK       NUMBER := 0; --工资是否锁定
  IS_AR_CONFIRM    NUMBER := 0;
  var_pay_area_cd           VARCHAR2(30);
  usrs        ref_cursor_type;
  VAR_DEPT_NO VARCHAR2(100) := REPLACE(IN_DEPTNO, '!', ',');

CURSOR PA_PAY_AREA_CD is

  SELECT T.DEPTID, T.PAY_AREA_CD,PA.PA_WITHHOLDING_LOCK_FLAG,T.ORG_NAME_LOCAL
   FROM HR_DEPARTMENT T, pa_progress_withholding PA
  WHERE T.PAY_AREA_CD IS NOT NULL
  AND T.CPNY_ID=PA.CPNY_ID
  AND T.DEPTID=PA.AR_DEPT_NO
  AND PA.EMP_TYPE_NO=DECODE(V_OBJECT,'yingyeyuan','219946','cuxiaoyuan','219948','')
  AND PA.PA_MONTH_STR=V_PA_MONTH_STR
    AND DEPTID IN (VAR_DEPT_NO)
  ;
BEGIN


        BEGIN

           SELECT COUNT(T.DEPTID)  INTO  str1
   FROM HR_DEPARTMENT T, pa_progress_withholding PA
  WHERE T.PAY_AREA_CD IS NOT NULL
  AND T.CPNY_ID=PA.CPNY_ID
  AND T.DEPTID=PA.AR_DEPT_NO
  AND PA.EMP_TYPE_NO=DECODE(V_OBJECT,'yingyeyuan','219946','cuxiaoyuan','219948','')
  AND PA.PA_MONTH_STR=V_PA_MONTH_STR
  AND PA.PA_WITHHOLDING_LOCK_FLAG = 1
    AND DEPTID IN (VAR_DEPT_NO);


        EXCEPTION
         WHEN NO_DATA_FOUND THEN
              str1 :=0;

         END;




        SELECT  NVL(COUNT(P.PERIOD_NAME), 0)  INTO IS_NO_TRANSFER
          FROM XXGLF_JE_S_IF  P
         WHERE P.USER_JE_CATEGORY_NAME = 'PROMOTER_ACCRUAL_CHINA'
           AND P.LEGAL_ENTITY_NAME = 'LGECH'
           AND P.PERIOD_NAME =
               SUBSTR(TO_CHAR(ADD_MONTHS(TO_DATE(V_PA_MONTH_STR, 'YYYYMM'), -1), 'YYYYMM'),
                      1,
                      4) || '-' ||
               SUBSTR(TO_CHAR(ADD_MONTHS(TO_DATE(V_PA_MONTH_STR, 'YYYYMM'), -1), 'YYYYMM'),
                      5,
                      2)
           AND P.PAY_AREA_NO = IN_DEPTNO
           AND P.ATTRIBUTE15 IN (select up.jobtype_no
                                   from HR_JOB_TYPE_SETUP up
                                  where up.jobtype_group_no = DECODE(V_OBJECT,'yingyeyuan','211812','cuxiaoyuan','211814','')
                                    and up.cpny_id = 'LGECH');





         IF  str1 = 0 THEN


           V_OUTPUT_STR := '工资未关闭,传送失败';


         ELSIF V_OBJECT = 'yingyeyuan'   THEN
          ---营业员预提 V_OBJECT = 'yingyeyuan'  THEN  ---营业员预提


          FOR PA_XUNHUAN IN PA_PAY_AREA_CD LOOP

              IF IS_NO_TRANSFER > 0 THEN

                V_OUTPUT_STR := PA_XUNHUAN.ORG_NAME_LOCAL||'预提已经传送,不可再次传送;';

              ELSE
               IF PA_XUNHUAN.PA_WITHHOLDING_LOCK_FLAG = 0 THEN

               V_OUTPUT_STR := PA_XUNHUAN.ORG_NAME_LOCAL||'工资未关闭,传送失败;';

              ELSE
                 AC_CAL_ACCRUAL_SALESMAN_PROC(P_JOB_FLAG,
                                       V_PA_MONTH_STR,
                                        PA_XUNHUAN.DEPTID,
                                        PA_XUNHUAN.PAY_AREA_CD,
                                       V_OUTPUT_STR,
                                       V_OUTPUT_STR);



              V_OUTPUT_STR := PA_XUNHUAN.ORG_NAME_LOCAL||'传送成功;' ;

              END IF;
              END IF;





            END LOOP;







        ELSIF V_OBJECT = 'cuxiaoyuan'     THEN
          --促销员预提



          FOR PA_CUXUNHUAN IN PA_PAY_AREA_CD LOOP

               IF IS_NO_TRANSFER > 0 THEN

                V_OUTPUT_STR :=  PA_CUXUNHUAN.ORG_NAME_LOCAL||'预提已经传送,不可再次传送;';

              ELSE

             IF PA_CUXUNHUAN.PA_WITHHOLDING_LOCK_FLAG = 0 THEN

               V_OUTPUT_STR := PA_CUXUNHUAN.ORG_NAME_LOCAL||'工资未关闭,传送失败;';

              ELSE
                     SP_CHRS_SND_ACC_PAY_TO_GERP(V_CPNY_ID,
                                      V_PA_MONTH_STR,
                                      PA_CUXUNHUAN.PAY_AREA_CD,
                                       PA_CUXUNHUAN.DEPTID,
                                      'Y',
                                      '01',
                                      P_JOB_FLAG);


                   V_OUTPUT_STR := PA_CUXUNHUAN.ORG_NAME_LOCAL||'传送成功;' ;
                END IF;
             END IF;

          END LOOP;



        END IF;


END;
/

