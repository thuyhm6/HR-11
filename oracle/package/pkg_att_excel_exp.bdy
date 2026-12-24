create or replace package body PKG_ATT_EXCEL_EXP is

  procedure PR_ATT_DATA(IN_AR_MONTH IN VARCHAR2,
                        IN_CPNY_ID   IN VARCHAR2,
                        IN_RET       IN OUT VARCHAR2) is
  
    CURSOR CUR_EMP_INFO  IS
        SELECT COUNT(SHOP_DEPT_NO), PERSON_ID, SHOP_DEPT_NO
                FROM HR_EMP_HISTORY_STATUS
               WHERE CPNY_ID = IN_CPNY_ID
                 AND AR_MONTH = IN_AR_MONTH
               GROUP BY PERSON_ID, AR_MONTH, SHOP_DEPT_NO;
  BEGIN
    DELETE FROM AR_MONTH_DETAIL_HTSV WHERE AR_MONTH = IN_AR_MONTH;
        FOR EMP_ROW IN CUR_EMP_INFO LOOP 
            INSERT INTO AR_MONTH_DETAIL_HTSV
              SELECT 
                 HR.PERSON_ID,
                 IN_AR_MONTH ,
                 HR.EMPID,
                 HR.LOCAL_NAME,
                 GET_DEPT_NAME(HR.DEPTNO,'zh') DEPT_NAME,
                 HR.DEPTNO,
                 HR.SHOP_DEPT_NO,
                 GET_GLOBAL_NAME(HR.POST_GRADE_NO, 'zh') POST_GRADE_NAME,
                 HR.POST_GRADE_NO,
                 HR.DUTY_NO,
                 HR.POST_FAMILY_NO,
                 GET_GLOBAL_NAME(HR.DUTY_NO, 'zh') DUTY_NAME,
                 (SELECT TO_CHAR(HRE.DATE_STARTED,'YYYY.MM.DD') FROM HR_EMPLOYEE HRE WHERE HRE.PERSON_ID = HR.PERSON_ID) DATE_STARTED,
                 (SELECT TO_CHAR(HRE.DATE_LEFT,'YYYY.MM.DD') FROM HR_EMPLOYEE HRE WHERE HRE.PERSON_ID = HR.PERSON_ID) DATE_LEFT,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '01',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_1,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '02',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_2,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '03',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_3,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '04',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_4,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '05',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_5,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '06',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_6,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '07',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_7,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '08',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_8,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '09',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_9,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '10',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_10,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '11',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_11,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '12',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_12,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '13',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_13,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '14',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_14,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '15',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_15,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '16',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_16,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '17',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_17,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '18',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_18,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '19',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_19,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '20',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_20,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '21',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_21,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '22',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_22,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '23',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_23,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '24',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_24,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '25',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_25,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '26',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_26,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '27',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_27,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '28',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_28,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '29',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_29,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '30',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_30,
                 PKG_ATT_EXCEL_EXP.AR_GET_DETAIL_VALUE(HR.PERSON_ID, IN_AR_MONTH || '31',IN_CPNY_ID, EMP_ROW.SHOP_DEPT_NO) DATE_31,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY_NO, 'NOATT', EMP_ROW.SHOP_DEPT_NO) NOATT,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY_NO, 'ATT', EMP_ROW.SHOP_DEPT_NO) ATT,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY_NO, 'WORK_HOUR', EMP_ROW.SHOP_DEPT_NO) WORK_HOUR,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY_NO, 'OT1', EMP_ROW.SHOP_DEPT_NO) OT1,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY_NO, 'OT2', EMP_ROW.SHOP_DEPT_NO) OT2,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY_NO, 'OT3', EMP_ROW.SHOP_DEPT_NO) OT3,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, '141454', 'LEAVE', EMP_ROW.SHOP_DEPT_NO) CASUAL_LEAVE,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, '141464', 'LEAVE', EMP_ROW.SHOP_DEPT_NO) SICK_LEAVE,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, '141455', 'LEAVE', EMP_ROW.SHOP_DEPT_NO) PAY_LEAVE,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, '141456', 'LEAVE', EMP_ROW.SHOP_DEPT_NO) ANNUAL_VACATION,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, '141458', 'LEAVE', EMP_ROW.SHOP_DEPT_NO) MARRIAGE_LEAVE,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, '141459', 'LEAVE', EMP_ROW.SHOP_DEPT_NO) BEREFT_LEAVE,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, '141460', 'LEAVE', EMP_ROW.SHOP_DEPT_NO) CHECK_MATERNITY_LEAVE,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, '141461', 'LEAVE', EMP_ROW.SHOP_DEPT_NO) MATERNITY_LEAVE,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, '141462', 'NURSING_LEAVE', EMP_ROW.SHOP_DEPT_NO) NURSING_LEAVE,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, '141465', 'LEAVE', EMP_ROW.SHOP_DEPT_NO) INDUSTRY_INJURY,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, '217878', 'LEAVE', EMP_ROW.SHOP_DEPT_NO) PEICHAN_JIA,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY_NO, 'ALLOWANCE', EMP_ROW.SHOP_DEPT_NO) RECEIVING_ALLOWANCE,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY_NO, 'TENCENT_OT', EMP_ROW.SHOP_DEPT_NO) TENCENT_OT,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY_NO, 'EWAICANBU_BJ', EMP_ROW.SHOP_DEPT_NO) EWAICANBU_BJ,
                 /** PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY, 'P_ACTIVITY_FEE', EMP_ROW.SHOP_DEPT_NO) P_ACTIVITY_FEE,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY, 'P_SHOP_SUB', EMP_ROW.SHOP_DEPT_NO) P_SHOP_SUB,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY, 'P_HEALTH_BT', EMP_ROW.SHOP_DEPT_NO) P_HEALTH_BT,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY, 'P_PINZHI_BT', EMP_ROW.SHOP_DEPT_NO) P_PINZHI_BT,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY, 'P_ZHIWU_BT', EMP_ROW.SHOP_DEPT_NO) P_ZHIWU_BT,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY, 'P_SHENGCHAN_BT', EMP_ROW.SHOP_DEPT_NO) P_SHENGCHAN_BT,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY, 'P_SPCIALSHOP_SUB', EMP_ROW.SHOP_DEPT_NO) P_SPCIALSHOP_SUB,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY, 'P_MULTIFUNCTIONAL_SUB', EMP_ROW.SHOP_DEPT_NO) P_MULTIFUNCTIONAL_SUB,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY, 'LUNCH_ALLOWANCE', EMP_ROW.SHOP_DEPT_NO) LUNCH_ALLOWANCE,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY, 'P_GAOWEN_BT', EMP_ROW.SHOP_DEPT_NO) P_GAOWEN_BT,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY, 'P_LENGDONG_BT', EMP_ROW.SHOP_DEPT_NO) P_LENGDONG_BT,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY, 'P_YEBU_BT', EMP_ROW.SHOP_DEPT_NO) P_YEBU_BT,
                 PKG_ATT_EXCEL_EXP.AR_GET_SUMMARY_VALUE(HR.PERSON_ID, IN_AR_MONTH,IN_CPNY_ID, HR.POST_FAMILY, 'P_TRAIN_FEE', EMP_ROW.SHOP_DEPT_NO) P_TRAIN_FEE,**/
                 AR.P_ACTIVITY_FEE,
                 AR.P_SHOP_SUB,
                 P_HEALTH_BT,
                 P_PINZHI_BT,
                 P_ZHIWU_BT,
                 P_SHENGCHAN_BT,
                 P_SPCIALSHOP_SUB,
                 P_MULTIFUNCTIONAL_SUB,
                 LUNCH_ALLOWANCE,
                 P_GAOWEN_BT,
                 P_LENGDONG_BT,
                 P_YEBU_BT,
                 P_TRAIN_FEE,
                 AR.REMARK,
                 NVL(AR.ACTIVITY,0) ACTIVITY,
                 AR.CREATE_DATE,
                 AR.CREATED_BY,
                 AR.UPDATE_DATE,
                 AR.UPDATED_BY
            FROM HR_EMP_HISTORY_STATUS HR,
                 AR_DETAIL_CONFIRM_HTSV AR
           WHERE HR.PERSON_ID = AR.PERSON_ID
             AND AR.AR_MONTH = IN_AR_MONTH
             AND HR.CPNY_ID = IN_CPNY_ID
             AND AR.CPNY_ID = IN_CPNY_ID
             AND AR.PERSON_ID = EMP_ROW.PERSON_ID
             AND AR.SHOP_DEPT_NO = EMP_ROW.SHOP_DEPT_NO
             and hr.SHOP_DEPT_NO = ar.SHOP_DEPT_NO
             AND HR.DATE_STR IN (
                 SELECT MAX(DATE_STR) FROM HR_EMP_HISTORY_STATUS HRE 
                 WHERE HRE.PERSON_ID = HR.PERSON_ID
                   AND HRE.AR_MONTH = IN_AR_MONTH
                   GROUP BY HRE.SHOP_DEPT_NO);
                   COMMIT; 
        END LOOP;
  END PR_ATT_DATA;
    /******************************
     获取日考勤明细
  *******************************/
  FUNCTION AR_GET_DETAIL_VALUE(IN_PERSON_ID   VARCHAR2,
                               IN_AR_DATE_STR VARCHAR2,
                               IN_CPNY_ID     VARCHAR2,
                               IN_DEPTNO VARCHAR2)
  
   RETURN VARCHAR2 IS
    VAR_DATE_STR    VARCHAR2(20);
    VAR_DATE_TYPE   VARCHAR2(20);
    VAR_QUANTITY    NUMBER(4, 2) := 0;
    VAR_AR_DATE_STR VARCHAR2(20) := SUBSTR(IN_AR_DATE_STR, 1, 4) || '/' ||
                                    SUBSTR(IN_AR_DATE_STR, 5, 2) || '/' ||
                                    SUBSTR(IN_AR_DATE_STR, 7, 2);
  
  BEGIN
    BEGIN
      EXECUTE IMMEDIATE 'SELECT MAX(DATE_TYPE)
                           FROM AR_DETAIL_' || IN_CPNY_ID || ' AR ,HR_EMP_HISTORY_STATUS HR
                          WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPTNO || '''
                            AND AR.PERSON_ID = ''' || IN_PERSON_ID || ''' 
                            AND AR.AR_DATE_STR = ''' || VAR_AR_DATE_STR || ''' '
        INTO VAR_DATE_TYPE;
      IF VAR_DATE_TYPE IS NULL THEN
        VAR_DATE_STR := ' ';
      ELSIF VAR_DATE_TYPE = '1440' THEN
        EXECUTE IMMEDIATE 'SELECT GET_GLOBAL_NAME(MAX(ITEM_NO),''zh''),SUM(QUANTITY)
                           FROM AR_DETAIL_' || IN_CPNY_ID || ' AR,HR_EMP_HISTORY_STATUS HR
                          WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND AR.PERSON_ID = ''' || IN_PERSON_ID || ''' 
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPTNO || '''
                            AND AR.AR_DATE_STR = ''' || VAR_AR_DATE_STR || ''' 
                            AND EXISTS (SELECT 1
                                FROM AR_ITEM
                               WHERE AR_ITEM.ITEM_NO = AR.ITEM_NO
                                 AND AR_ITEM.ITEM_GROUP_CODE = ''1431'')'
          INTO VAR_DATE_STR, VAR_QUANTITY;
        IF VAR_QUANTITY > 0 THEN
          VAR_DATE_STR := REPLACE(VAR_DATE_STR, '假', '') || VAR_QUANTITY;
        ELSE
          EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' || IN_CPNY_ID || ' AR,HR_EMP_HISTORY_STATUS HR
                          WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPTNO || '''
                            AND AR.PERSON_ID = ''' || IN_PERSON_ID || ''' 
                            AND AR.AR_DATE_STR = ''' || VAR_AR_DATE_STR || ''' 
                            AND AR.ITEM_NO IN (''141439'',''14015981'',''218198'',''141444'',''14016213'')'
            INTO VAR_QUANTITY;
          IF VAR_QUANTITY > 0 THEN
            VAR_DATE_STR := VAR_QUANTITY;
          ELSE
            EXECUTE IMMEDIATE 'SELECT GET_GLOBAL_NAME(MAX(ITEM_NO),''zh''),SUM(QUANTITY)
                             FROM AR_DETAIL_' || IN_CPNY_ID || ' AR,HR_EMP_HISTORY_STATUS HR
                          WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPTNO || '''
                            AND AR.PERSON_ID = ''' || IN_PERSON_ID || ''' 
                            AND AR.AR_DATE_STR = ''' || VAR_AR_DATE_STR || ''' 
                            AND AR.ITEM_NO IN ( ''141443'',''14015448'')'
              INTO VAR_DATE_STR, VAR_QUANTITY;
            IF VAR_QUANTITY > 0 THEN
              VAR_DATE_STR := SUBSTR(VAR_DATE_STR, 1, 1) || VAR_QUANTITY;
            END IF;
          END IF;
        END IF;
      ELSE
      
        EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                             FROM AR_DETAIL_' || IN_CPNY_ID || ' AR,HR_EMP_HISTORY_STATUS HR
                            WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPTNO || '''
                            AND AR.PERSON_ID = ''' || IN_PERSON_ID || ''' 
                            AND AR_DATE_STR = ''' || VAR_AR_DATE_STR || ''' 
                            AND ITEM_NO IN (''14016214'', ''278598'',''278599'',''141445'',''141446'',''141452'',''141453'')'
          INTO VAR_QUANTITY;
        IF VAR_QUANTITY > 0 THEN
          VAR_DATE_STR := VAR_QUANTITY || '';
        ELSE
          VAR_DATE_STR := '休';
        END IF;
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
        VAR_DATE_STR := '';
    END;
    RETURN VAR_DATE_STR;
  END AR_GET_DETAIL_VALUE;
  
  FUNCTION AR_GET_SUMMARY_VALUE(IN_PERSON_ID    VARCHAR2,
                                IN_AR_MONTH_STR VARCHAR2,
                                IN_CPNY_ID      VARCHAR2,
                                IN_POST_FAMILY  VARCHAR2,
                                IN_TYPE         VARCHAR2,
                                IN_DEPT_NO      VARCHAR2)
  
   RETURN VARCHAR2 IS
    VAR_DATE_STR      VARCHAR2(50);
    VAR_QUANTITY      NUMBER(9, 2) := 0;
    VAR_TEMP          NUMBER(9, 2) := 0;
    VAR_EMP_TYPE_CODE VARCHAR2(20);
    VAR_QUANTITY1      NUMBER(9, 2) := 0;
  BEGIN
    BEGIN
      IF IN_TYPE = 'NOATT' THEN
      
        EXECUTE IMMEDIATE 'SELECT COUNT(1) FROM (SELECT COUNT(1)
                           FROM AR_DETAIL_' ||IN_CPNY_ID || ' AR,HR_EMP_HISTORY_STATUS HR 
                            WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPT_NO || '''
                            AND AR.PERSON_ID = ''' ||IN_PERSON_ID || '''  
                            AND AR_MONTH_STR = ''' ||IN_AR_MONTH_STR || ''' 
                            AND DATE_TYPE = ''1440'' 
                     GROUP BY AR_DATE_STR)'
          INTO VAR_TEMP;
      
        EXECUTE IMMEDIATE 'SELECT COUNT(1) FROM (SELECT COUNT(1)
                           FROM AR_DETAIL_' ||IN_CPNY_ID || ' AR,HR_EMP_HISTORY_STATUS HR 
                            WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPT_NO || '''
                            AND AR.PERSON_ID = ''' ||IN_PERSON_ID || ''' 
                           AND AR_MONTH_STR = ''' || IN_AR_MONTH_STR || ''' 
                           AND DATE_TYPE = ''1440'' 
                           AND ITEM_NO IN (''141439'',''14015448'',''14015981'',''218198'',''141444'',''14016213'')
                     GROUP BY AR_DATE_STR)'
          INTO VAR_QUANTITY;
        VAR_QUANTITY := VAR_TEMP - VAR_QUANTITY;
      ELSIF IN_TYPE = 'ATT' THEN
        EXECUTE IMMEDIATE 'SELECT COUNT(1) FROM (SELECT COUNT(1)
                           FROM AR_DETAIL_' ||IN_CPNY_ID || ' AR,HR_EMP_HISTORY_STATUS HR 
                            WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPT_NO || '''
                            AND AR.PERSON_ID = ''' ||IN_PERSON_ID || ''' 
                           AND AR_MONTH_STR = ''' ||IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141439'',''14015448'',''14016214'',
                                        ''14015981'',
                                        ''278598'',
                                        ''278599'',
                                        ''218198'',
                                        ''141444'',
                                        ''141445'',
                                        ''141446'',
                                        ''141452'',
                                        ''141453'',
                                        ''14016213'',
                                        ''141468'',
                                        ''14013806'',
                                        ''14013807''
                                        )
                     GROUP BY AR_DATE_STR)'
          INTO VAR_QUANTITY;
      ELSIF IN_TYPE = 'WORK_HOUR' THEN
          ---除去加班转调休时长 加上使用调休时长 后加MXQ
       IF IN_CPNY_ID = 'HTSV' THEN 
        EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||IN_CPNY_ID || ' AR,HR_EMP_HISTORY_STATUS HR 
                            WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPT_NO || '''
                            AND AR.PERSON_ID = ''' ||IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141439'',''14015448'',
                                        ''278598'',
                                        ''278599'',
                                        ''218198'',
                                        ''141444'',
                                        ''141445'',
                                        ''141446'',
                                        ''141462'',
                                        ''14013845''
                                        )'
          INTO VAR_QUANTITY;
        ELSE
                  EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||IN_CPNY_ID || ' AR,HR_EMP_HISTORY_STATUS HR 
                            WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPT_NO || '''
                            AND AR.PERSON_ID = ''' ||IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141439'',''14015448'',''14016214'',
                                        ''14015981'',
                                        ''278598'',
                                        ''278599'',
                                        ''218198'',
                                        ''141444'',
                                        ''141445'',
                                        ''141446'',
                                        ''141452'',
                                        ''141453'',
                                        ''14016213'',
                                        ''141462''
                                        )'
          INTO VAR_QUANTITY;
        END IF ;
       VAR_QUANTITY := VAR_QUANTITY - VAR_QUANTITY1; 
      ELSIF IN_TYPE = 'OT1' THEN
      
        IF IN_CPNY_ID IN ('SPC_SH', 'SPC_NJ', 'SPC_HZ') AND
           PKG_TEMP_EMP_PROCESS.GET_EMP_TYPE_FLAG(IN_CPNY_ID,
                                                  IN_PERSON_ID,
                                                  IN_POST_FAMILY) = 1 THEN
          SELECT MAX(EMP_TYPE_CODE)
            INTO VAR_EMP_TYPE_CODE
            FROM HR_EMPLOYEE
           WHERE PERSON_ID = IN_PERSON_ID;
        
          IF VAR_EMP_TYPE_CODE = '14015550' THEN
            VAR_QUANTITY := 0;
          ELSE
            EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                              IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141439'',''14015448'',''14016214'',
                                        ''14015981'',
                                        ''278598'',
                                        ''278599'',
                                        ''218198'',
                                        ''141444'',
                                        ''141445'',
                                        ''141446'',
                                        ''141452'',
                                        ''141453'',
                                        ''141459'',
                                        ''14016213'',
                                        ''141462''
                                        )'
              INTO VAR_QUANTITY;
            IF VAR_QUANTITY > 0 THEN
              --SPC_HZ 杭州额定工时167 不变
              IF IN_CPNY_ID = 'SPC_HZ' THEN
                VAR_TEMP := 167;
              ELSE
                SELECT COUNT(1) * 8
                  INTO VAR_TEMP
                  FROM AR_CALENDER AR
                 WHERE CPNY_ID = IN_CPNY_ID
                   AND AR.TYPEID = 1440
                   AND DDATE_STR LIKE SUBSTR(IN_AR_MONTH_STR, 1, 4) || '/' ||
                       SUBSTR(IN_AR_MONTH_STR, 5, 2) || '%'
                   AND EXISTS
                 (SELECT 1
                          FROM HR_EMP_HISTORY_STATUS HR
                         WHERE HR.DATE_STR = AR.DDATE_STR
                           AND HR.PERSON_ID = IN_PERSON_ID);
              END IF;
              IF IN_CPNY_ID = 'SPC_SH' THEN
                EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                                  IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                                  IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                                  IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141439'',''14015448'',''218198'',''141444'',''141456'',
                               ''141455'',''141458'',''141459'',''141460'',''141461'',''141462'',''141464'',
                               ''141465'',''217878'',''218125'',''9300''
                                        )'
                           ---2017.06.02 看下是不是状态多了
                  INTO VAR_QUANTITY;
              ELSE
                EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141439'',''14015448'',''218198'',''141444'',''141456'',''141459'',''141462''
                                        )'
                  INTO VAR_QUANTITY;
              END IF;
            
              VAR_QUANTITY := VAR_QUANTITY - VAR_TEMP;
            ELSE
              VAR_QUANTITY := 0;
            END IF;
          END IF;
        ELSIF IN_CPNY_ID IN ('HTSV') THEN
          EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||IN_CPNY_ID || ' AR,HR_EMP_HISTORY_STATUS HR 
                            WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPT_NO || '''
                            AND AR.PERSON_ID = ''' ||IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''218198'',''141444''
                                        )'
            INTO VAR_QUANTITY;
        ELSE
          EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''218198'',''141444''
                                        )'
            INTO VAR_QUANTITY;
        END IF;
      ELSIF IN_TYPE = 'OT2' THEN 
        EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||IN_CPNY_ID || ' AR,HR_EMP_HISTORY_STATUS HR 
                            WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPT_NO || '''
                            AND AR.PERSON_ID = ''' ||IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141445'',''278598''
                                        )'
          INTO VAR_QUANTITY;
      ELSIF IN_TYPE = 'OT3' THEN
        EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||IN_CPNY_ID || ' AR,HR_EMP_HISTORY_STATUS HR 
                            WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPT_NO || '''
                            AND AR.PERSON_ID = ''' ||IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141446'',''278599''
                                        )'
          INTO VAR_QUANTITY;
      ELSIF IN_TYPE = 'TENCENT_OT' THEN
        EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||IN_CPNY_ID || 'AR,HR_EMP_HISTORY_STATUS HR 
                            WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPT_NO || '''
                            AND AR.PERSON_ID = ''' ||IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''80000237'')'
          INTO VAR_QUANTITY;
      ELSIF IN_TYPE = 'LEAVE' THEN
        --休假查询时IN_POST_FAMILY  为item_no
        EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||IN_CPNY_ID || ' AR,HR_EMP_HISTORY_STATUS HR 
                            WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPT_NO || '''
                            AND AR.PERSON_ID = ''' ||IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO = ''' ||IN_POST_FAMILY || ''''
          INTO VAR_QUANTITY;
      ELSIF IN_TYPE = 'NURSING_LEAVE' THEN
        --哺乳假
        EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||IN_CPNY_ID || ' AR,HR_EMP_HISTORY_STATUS HR 
                            WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPT_NO || '''
                            AND AR.PERSON_ID = ''' ||IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141462'',''14013787'')'
          INTO VAR_QUANTITY;
      ELSIF IN_TYPE = 'TARDINESS_EARLYDAY' THEN
        --迟到早退
        EXECUTE IMMEDIATE 'SELECT COUNT(1)
                           FROM AR_DETAIL_' ||IN_CPNY_ID || ' AR,HR_EMP_HISTORY_STATUS HR 
                            WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPT_NO || '''
                            AND AR.PERSON_ID = ''' ||IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141441'',''141442'')'
          INTO VAR_QUANTITY;
      ELSIF IN_TYPE = 'ABSENTEEISM' THEN
        --旷工
        EXECUTE IMMEDIATE 'SELECT COUNT(1)
                           FROM AR_DETAIL_' ||IN_CPNY_ID || ' AR,HR_EMP_HISTORY_STATUS HR 
                            WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPT_NO || '''
                            AND AR.PERSON_ID = ''' ||IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141443'')'
          INTO VAR_QUANTITY;
      ELSIF IN_TYPE = 'OTHER_LEAVE' THEN
        --除事假、病假意外其它假别
        EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||IN_CPNY_ID || 'AR,HR_EMP_HISTORY_STATUS HR 
                            WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPT_NO || '''
                            AND AR.PERSON_ID = ''' ||IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||IN_AR_MONTH_STR || ''' 
                          AND ITEM_NO IN (SELECT ITEM_NO FROM AR_ITEM 
                                       WHERE ITEM_GROUP_CODE = ''1431'' 
                                             AND ACTIVITY = ''1'' 
                                             AND ITEM_NO NOT IN (''141454'',''141465''))'
        
          INTO VAR_QUANTITY;
      ELSIF IN_TYPE = 'ALMUERZO' THEN
      
        SELECT MAX(EMP_TYPE_CODE)
          INTO VAR_EMP_TYPE_CODE
          FROM HR_EMPLOYEE
         WHERE PERSON_ID = IN_PERSON_ID;
      
         IF VAR_EMP_TYPE_CODE = '14015550' THEN
              VAR_QUANTITY := 0;
         ELSE
              --正餐
              EXECUTE IMMEDIATE 'SELECT COUNT(1)
                               FROM AR_DETAIL_' ||
                                IN_CPNY_ID || ' AR,HR_EMP_HISTORY_STATUS HR 
                            WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPT_NO || '''
                            AND AR.PERSON_ID = ''' ||IN_PERSON_ID || ''' 
                                AND AR_MONTH_STR = ''' ||IN_AR_MONTH_STR || ''' 
                              AND ITEM_NO IN (''141439'',''141446'',''278599'',''14016214'')
                              AND QUANTITY >= 4'
                INTO VAR_QUANTITY;
          END IF;
      END IF;
      IF IN_CPNY_ID = 'HTSV' THEN
        IF IN_TYPE = 'EWAICANBU_BJ' THEN
          --北京餐补额外
          EXECUTE IMMEDIATE 'SELECT COUNT(1)
                             FROM AR_DETAIL_'||IN_CPNY_ID ||'AR,HR_EMP_HISTORY_STATUS HR 
                            WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPT_NO || '''
                            AND AR.PERSON_ID = '''||IN_PERSON_ID ||''' 
                            AND AR_MONTH_STR = '''||IN_AR_MONTH_STR||''' 
                            AND ITEM_NO IN (''14016214'',
                                            ''80000249'', 
                                            ''14015981'',
                                            ''278598'', 
                                            ''218198'',
                                            ''141444'',
                                            ''141445'', 
                                            ''141452'',
                                            ''141453'',
                                            ''14016213'',
                                            ''80000237''
                                            )
                            AND QUANTITY >= 4'
            INTO VAR_QUANTITY; 
        ELSIF IN_TYPE = 'ALLOWANCE' THEN
          --收银津贴
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(ALLOWANCE,0))
                             FROM AR_SHOP_SHIFT AR,HR_EMP_HISTORY_STATUS HR 
                            WHERE AR.PERSON_ID = HR.PERSON_ID
                            AND AR.AR_DATE_STR = HR.DATE_STR
                            AND HR.SHOP_DEPT_NO = ''' || IN_DEPT_NO || '''
                            AND AR.PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND TO_CHAR(TO_DATE(AR_date_str,''YYYY/MM/DD''),''YYYYMM'') = ''' ||
                            IN_AR_MONTH_STR || ''''
            INTO VAR_QUANTITY;
       /** ELSIF IN_TYPE = 'P_SPCIALSHOP_SUB' THEN
          --特殊店铺补助
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_SPCIALSHOP_SUB,0))
                             FROM AR_DETAIL_CONFIRM AR 
                            WHERE PERSON_ID = '''||IN_PERSON_ID||''' 
                              AND AR_MONTH = '''||IN_AR_MONTH_STR ||'''
                              AND DEPT_NO  ''' || IN_DEPT_NO || ''''
            INTO VAR_QUANTITY;   
        ELSIF IN_TYPE = 'P_ACTIVITY_FEE' THEN
          --活动费 
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_ACTIVITY_FEE,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || '''
                            AND DEPT_NO  ''' || IN_DEPT_NO || ''''
            INTO VAR_QUANTITY;
         ELSIF IN_TYPE = 'P_SHOP_SUB' THEN
          --店铺补助 
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_SHOP_SUB,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || '''
                            AND DEPT_NO  ''' || IN_DEPT_NO || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'P_HEALTH_BT' THEN
          --卫生津贴 
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_HEALTH_BT,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || '''
                            AND DEPT_NO  ''' || IN_DEPT_NO || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'P_PINZHI_BT' THEN
          --品质津贴
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_PINZHI_BT,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || '''
                            AND DEPT_NO  ''' || IN_DEPT_NO || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'P_ZHIWU_BT' THEN
          --职务津贴
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_ZHIWU_BT,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || '''
                            AND DEPT_NO  ''' || IN_DEPT_NO || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'P_SHENGCHAN_BT' THEN
          --生产津贴
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_SHENGCHAN_BT,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || '''
                            AND DEPT_NO  ''' || IN_DEPT_NO || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'P_MULTIFUNCTIONAL_SUB' THEN
          --多功能技师补助
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_MULTIFUNCTIONAL_SUB,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || '''
                            AND DEPT_NO  ''' || IN_DEPT_NO || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'LUNCH_ALLOWANCE' THEN
          --餐补
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(LUNCH_ALLOWANCE,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || '''
                            AND DEPT_NO  ''' || IN_DEPT_NO || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'P_GAOWEN_BT' THEN
          --高温津贴
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_GAOWEN_BT,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || '''
                            AND DEPT_NO  ''' || IN_DEPT_NO || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'P_LENGDONG_BT' THEN
          --冷冻补贴
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_LENGDONG_BT,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || '''
                            AND DEPT_NO  ''' || IN_DEPT_NO || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'P_YEBU_BT' THEN
          --夜补奖金
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_YEBU_BT,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || '''
                            AND DEPT_NO  ''' || IN_DEPT_NO || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'P_TRAIN_FEE' THEN
          --扣除培训费用
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_TRAIN_FEE,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||IN_AR_MONTH_STR || '''
                              AND DEPT_NO  ''' || IN_DEPT_NO || ''''
            INTO VAR_QUANTITY;    **/ 
        END IF;
      END IF;
      IF VAR_QUANTITY <= 0 THEN
        VAR_DATE_STR := ' ';
      ELSE
        VAR_DATE_STR := VAR_QUANTITY || '';
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
        VAR_DATE_STR := '';
    END;
    RETURN VAR_DATE_STR;
  END AR_GET_SUMMARY_VALUE;
  /******************************
     月考勤确认申请
  *******************************/
  PROCEDURE AR_SUMMARY_INIT(V_AR_MONTH IN VARCHAR2,
                            V_CPNY_ID  IN VARCHAR2,
                            V_RET      IN OUT VARCHAR2) is
  
  BEGIN
    V_RET := 'OK';  
    IF V_CPNY_ID = 'HTSV' THEN
       INSERT INTO AR_DETAIL_CONFIRM_HTSV
        (seq,AR_MONTH, CPNY_ID, PERSON_ID, ACTIVITY,SHOP_DEPT_NO)
        SELECT ar_detail_confirm_HTSV_seq.nextval, V_AR_MONTH, V_CPNY_ID, PERSON_ID, 0,SHOP_DEPT_NO FROM (
                  SELECT V_AR_MONTH, V_CPNY_ID, HE.PERSON_ID, 0,SHOP_DEPT_NO
                    from hr_emp_history_status HE,HR_EMPLOYEE HR
                   where HE.AR_MONTH = V_AR_MONTH
                     AND HE.CPNY_ID = V_CPNY_ID
                     AND HE.PERSON_ID = HR.PERSON_ID
                     AND  HR.DATE_STARTED < ADD_MONTHS(TO_DATE(V_AR_MONTH, 'YYYYMM'), 1)
                     AND (HR.DATE_LEFT IS NULL OR HR.DATE_LEFT > TO_DATE(V_AR_MONTH, 'YYYYMM'))
                     AND NOT EXISTS (SELECT 1
                        FROM AR_DETAIL_CONFIRM_HTSV AR
                       WHERE AR.PERSON_ID = HE.PERSON_ID
                       AND AR.SHOP_DEPT_NO = HE.SHOP_DEPT_NO
                         AND AR.AR_MONTH = V_AR_MONTH)
                   GROUP BY HE.PERSON_ID, HE.LOCAL_NAME, SHOP_DEPT_NO, HE.CPNY_ID);
    END IF;
  
    DELETE FROM AR_DETAIL_CONFIRM_HTSV AR
     WHERE AR_MONTH = V_AR_MONTH
       AND CPNY_ID = V_CPNY_ID
       AND NOT EXISTS
     (SELECT 1
              FROM HR_EMPLOYEE HR
             WHERE HR.PERSON_ID = AR.PERSON_ID
               AND HR.EMPID NOT LIKE '111111%'
               AND CPNY_ID = V_CPNY_ID
               AND HR.DATE_STARTED <
                   ADD_MONTHS(TO_DATE(V_AR_MONTH, 'YYYYMM'), 1)
               AND (HR.DATE_LEFT IS NULL OR
                   HR.DATE_LEFT > TO_DATE(V_AR_MONTH, 'YYYYMM')));
  EXCEPTION
    WHEN OTHERS THEN
      v_ret := SQLCODE ||
               '--ERROR: PKG_TEMP_EMP_PROCESS.AR_SUMMARY_INIT -- ' ||
               SQLERRM;
  end AR_SUMMARY_INIT;
  /******************************
     月考勤确认申请
  *******************************/
  PROCEDURE AR_SUMMARY_APPLY(V_PERSON_ID IN VARCHAR2,
                             V_AR_MONTH  IN VARCHAR2,
                             V_CPNY_ID   IN VARCHAR2,
                             V_EMPIDS    IN VARCHAR2,
                             V_RET       IN OUT VARCHAR2) is
  
  BEGIN
    V_RET := 'OK';
  
    EXECUTE IMMEDIATE 'UPDATE AR_DETAIL_CONFIRM_HTSV CON
       SET ACTIVITY = 3, CREATE_DATE = SYSDATE, CREATED_BY = ''' ||
                      V_PERSON_ID || '''
     WHERE AR_MONTH = ''' || V_AR_MONTH || '''
       AND PERSON_ID IN (' || V_EMPIDS || ')';
  
    EXECUTE IMMEDIATE 'UPDATE AR_DETAIL_' || V_CPNY_ID ||
                      ' CON
       SET LOCK_YN = ''Y'', UPDATE_DATE = SYSDATE, UPDATED_BY = ''' ||
                      V_PERSON_ID || ''' 
     WHERE AR_MONTH_STR = ''' || V_AR_MONTH || ''' 
       AND LOCK_YN = ''N'' 
       AND PERSON_ID IN (' || V_EMPIDS || ')';
    /*EXECUTE IMMEDIATE 'UPDATE AR_DETAIL_' || V_CPNY_ID || ' CON
      SET LOCK_YN = ''Y'', UPDATE_DATE = SYSDATE, UPDATED_BY = ''' || V_PERSON_ID || ''' 
    WHERE AR_MONTH_STR = ''' || V_AR_MONTH || ''' 
      AND LOCK_YN = ''N''
      AND EXISTS (SELECT 1
             FROM HR_EMPLOYEE HR, AR_SUPERVISOR_INFO AR
            WHERE HR.DEPTNO = AR.DEPTNO
              AND AR.PERSON_ID = ''' || V_PERSON_ID || ''' 
              AND HR.CPNY_ID = ''' || V_CPNY_ID || ''' 
              AND CON.PERSON_ID = HR.PERSON_ID)';*/
  EXCEPTION
    WHEN OTHERS THEN
      v_ret := SQLCODE ||
               '--ERROR: PKG_TEMP_EMP_PROCESS.AR_SUMMARY_APPLY -- ' ||
               SQLERRM;
  end AR_SUMMARY_APPLY;

  /******************************
     月考勤确认申请
  *******************************/
  PROCEDURE AR_SUMMARY_CONFIRM(V_PERSON_ID IN VARCHAR2,
                               V_AR_MONTH  IN VARCHAR2,
                               V_CPNY_ID   IN VARCHAR2,
                               V_EMPIDS    IN VARCHAR2,
                               V_ACTIVITY  IN VARCHAR2,
                               V_RET       IN OUT VARCHAR2) is
  
  BEGIN
    V_RET := 'OK';
  
    EXECUTE IMMEDIATE 'UPDATE AR_DETAIL_CONFIRM CON
       SET ACTIVITY = ' || V_ACTIVITY ||
                      ', UPDATE_DATE = SYSDATE, UPDATED_BY = ''' ||
                      V_PERSON_ID || '''
     WHERE AR_MONTH = ''' || V_AR_MONTH || '''
       AND ACTIVITY = 3
       AND PERSON_ID IN (' || V_EMPIDS || ')';
  --否决
    IF V_ACTIVITY = 2 THEN
      EXECUTE IMMEDIATE 'UPDATE AR_DETAIL_' || V_CPNY_ID ||
                        ' CON
      SET LOCK_YN = ''N'', UPDATE_DATE = SYSDATE, UPDATED_BY = ''' ||
                        V_PERSON_ID || ''' 
    WHERE AR_MONTH_STR = ''' || V_AR_MONTH || ''' 
      AND LOCK_YN = ''Y''
      AND PERSON_ID IN (' || V_EMPIDS || ')';
      
          EXECUTE IMMEDIATE 'UPDATE AR_DETAIL_CONFIRM CON
       SET ACTIVITY = ' || V_ACTIVITY ||
                      ', UPDATE_DATE = SYSDATE, UPDATED_BY = ''' ||
                      V_PERSON_ID || '''
     WHERE AR_MONTH = ''' || V_AR_MONTH || '''
       AND PERSON_ID IN (' || V_EMPIDS || ')';
    END IF;
    --通过
    IF V_ACTIVITY = 1 THEN
      IF V_CPNY_ID = 'HTSV'THEN 
        PKG_TEMP_EMP_PROCESS.AR_PA_SUMMARY_HTSV(V_PERSON_ID ,
                                 V_AR_MONTH  ,
                                 V_EMPIDS   ,
                                 V_RET);
      END IF;
    END IF;
    /*EXECUTE IMMEDIATE 'UPDATE AR_DETAIL_' || V_CPNY_ID || ' CON
      SET LOCK_YN = ''Y'', UPDATE_DATE = SYSDATE, UPDATED_BY = ''' || V_PERSON_ID || ''' 
    WHERE AR_MONTH_STR = ''' || V_AR_MONTH || ''' 
      AND LOCK_YN = ''N''
      AND EXISTS (SELECT 1
             FROM HR_EMPLOYEE HR, AR_SUPERVISOR_INFO AR
            WHERE HR.DEPTNO = AR.DEPTNO
              AND AR.PERSON_ID = ''' || V_PERSON_ID || ''' 
              AND HR.CPNY_ID = ''' || V_CPNY_ID || ''' 
              AND CON.PERSON_ID = HR.PERSON_ID)';*/
  EXCEPTION
    WHEN OTHERS THEN
      v_ret := SQLCODE ||
               '--ERROR: PKG_TEMP_EMP_PROCESS.AR_SUMMARY_CONFIRM -- ' ||
               SQLERRM;
  end AR_SUMMARY_CONFIRM;
  
  --验证导入员工日历明细
  procedure PR_CALENDAR_VALID_DATA(V_PERSON_ID IN VARCHAR2,
                                    V_CPNY_ID   IN VARCHAR2,
                                    V_RET       IN OUT VARCHAR2) is
    V_ERR_CODE VARCHAR2(10);
    V_ERR_CNT  NUMERIC(10);
    
  BEGIN
    V_ERR_CODE := 'OK';
    --DELETE FROM AR_SCHEDULE_TEMP WHERE EMPLOYEE_ID IS NULL;
    --整理日期格式
    
    --初始化错误提示, 整理日期格式
    UPDATE AR_SCHEDULE_TEMP A
       SET A.UPLOAD_ERROR_MSG = '', A.RESULT_FLAG = 'N',
           A.AR_DATE_STR = REPLACE(REPLACE(A.AR_DATE_STR,'.','/'),'-','/')
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID;
    --去除数据中的空格
    UPDATE AR_SCHEDULE_TEMP A
       SET A.EMPLOYEE_ID           = trim(A.EMPLOYEE_ID),
           A.AR_DATE_STR      = trim(A.AR_DATE_STR)
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID;
       
       --上传数据重复数据检查
    UPDATE AR_SCHEDULE_TEMP A
       SET A.UPLOAD_ERROR_MSG = A.UPLOAD_ERROR_MSG || '[Upload data duplication]', --上传数据重复
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND (EMPLOYEE_ID, AR_DATE_STR) IN
           (SELECT B.EMPLOYEE_ID,
                   B.AR_DATE_STR
              FROM AR_SCHEDULE_TEMP B
             WHERE B.CPNY_ID = V_CPNY_ID
               AND B.UPLOAD_BY = V_PERSON_ID
             GROUP BY B.EMPLOYEE_ID,
                      B.AR_DATE_STR
            HAVING COUNT(1) > 1);
  
    --1:员工号验证
    UPDATE AR_SCHEDULE_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[Have not employee no]',--社号不存在
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND NOT EXISTS (SELECT 1
              FROM HR_EMPLOYEE HR
             WHERE HR.EMPID = A.EMPLOYEE_ID
               AND HR.CPNY_ID = V_CPNY_ID);
               
    UPDATE AR_SCHEDULE_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[Date format fail]',--社号不存在
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND LENGTH(A.AR_DATE_STR) <> 10;
    
    --结果返回
    SELECT COUNT(1)
      INTO V_ERR_CNT
      FROM AR_SCHEDULE_TEMP A
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND A.RESULT_FLAG = 'E';
    IF V_ERR_CNT > 0 THEN
      V_ERR_CODE := 'NG';
    ELSE
      V_ERR_CODE := 'OK';
    END IF;
  
    v_ret := V_ERR_CODE;
  EXCEPTION
    WHEN OTHERS THEN
      v_ret := SQLCODE ||
               '--ERROR: PKG_TEMPSALES_EXCEL_IMP.PR_CALENDAR_VALID_DATA -- ' ||
               SQLERRM;
  end PR_CALENDAR_VALID_DATA;
  
  --导入员工日历
  procedure PR_IMPORT_CALENDAR_DATA(V_PERSON_ID IN VARCHAR2,
                                    V_CPNY_ID   IN VARCHAR2,
                                    V_RET       IN OUT VARCHAR2) is
    V_ERR_CODE VARCHAR2(10);
    V_ERR_CNT  NUMERIC(10);
    V_AFFIRM_COUNT_STR VARCHAR2(5000);
    V_AFFIRM_COUNT NUMBER;
  BEGIN
    V_RET := 'OK';
    DELETE FROM AR_SCHEDULE_HTSV T WHERE EXISTS (SELECT 1 FROM AR_SCHEDULE_TEMP TEMP 
			    WHERE T.PERSON_ID = GET_PERSON_ID(TEMP.EMPLOYEE_ID) 
                AND T.AR_DATE_STR = TEMP.AR_DATE_STR 
                AND TEMP.UPLOAD_BY = V_PERSON_ID);
                
    INSERT INTO AR_SCHEDULE_HTSV
			  (PK_NO,
			   PERSON_ID,
			   TYPEID,
			   SHIFT_NO,
			   AR_DATE_STR,
			   LOCK_YN,
         REMARK,
			   CREATE_DATE,
			   CREATED_BY,
			   CREATED_IP)
			
			  (SELECT Ar_Schedule_Seq.NEXTVAL,
			   GET_PERSON_ID(TEMP.EMPLOYEE_ID),
			   TEMP.DATE_TYPE,
			   TEMP.SHIFT_NO,
			   TEMP.AR_DATE_STR,
			   'N',
         TEMP.REMARK,
			   SYSDATE,
			   TEMP.UPLOAD_BY,
			   TEMP.CREATED_IP FROM AR_SCHEDULE_TEMP TEMP
			    WHERE TEMP.UPLOAD_BY = V_PERSON_ID); 
    
    
  EXCEPTION
    WHEN OTHERS THEN
      v_ret := SQLCODE ||
               '--ERROR: PKG_TEMPSALES_EXCEL_IMP.PR_IMPORT_CALENDAR_DATA -- ' ||
               SQLERRM;
  end PR_IMPORT_CALENDAR_DATA;
  
end PKG_ATT_EXCEL_EXP;
/

