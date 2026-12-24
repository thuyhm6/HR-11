create or replace function AR_GET_SHOP_DETAIL(IN_DATE_STR  VARCHAR2,
                                              IN_DEPT_NAME VARCHAR2,
                                              IN_CPNY_ID   VARCHAR2,
                                              IN_TYPE      VARCHAR2)
  return NUMBER is
  OUT_COUNT NUMBER :=0;
  /**
            计算店铺每天情况 
    IN_TYPE ZS : 总数
            YZ : 总数 - 未做
            WZ :未做考勤
  **/
begin
  IF IN_DEPT_NAME IS NOT NULL THEN 
      IF IN_TYPE = 'ZS' THEN
        SELECT COUNT(1)
          INTO OUT_COUNT
          FROM HR_EMP_HISTORY_STATUS HR
         WHERE get_shop_name(DEPTNO, 'zh') = IN_DEPT_NAME
           AND CPNY_ID = IN_CPNY_ID
           AND HR.DEPTNO IS NOT NULL
           AND HR.EMPID NOT LIKE '111111%'
           AND HR.DATE_STR = IN_DATE_STR
           AND POST_FAMILY IN ('14015815', '14015816');
      ELSIF IN_TYPE = 'WZ' THEN
        IF IN_CPNY_ID IN ('HTSV','SPC_DL','HAE') THEN 
          SELECT COUNT(1)
            INTO OUT_COUNT
            FROM AR_SHOP_SHIFT AR, HR_EMP_HISTORY_STATUS HR
           WHERE AR.PERSON_ID = HR.PERSON_ID
             AND HR.CPNY_ID = IN_CPNY_ID
             AND AR.AR_DATE_STR = IN_DATE_STR
             AND HR.DATE_STR = IN_DATE_STR
             AND HR.DEPTNO IS NOT NULL
             AND HR.EMPID NOT LIKE '111111%'
             AND POST_FAMILY IN ('14015815', '14015816')
             AND get_shop_name(HR.DEPTNO, 'zh') = IN_DEPT_NAME
             AND ((ITEM_NO IS NULL AND CONFIRM_ITEM_NO IS NULL AND
                 FINAL_CONFIRM_ITEM_NO IS NULL) OR
                 (ITEM_NO = '141443' AND CONFIRM_ITEM_NO = '141443' AND
                 FINAL_CONFIRM_ITEM_NO = '141443'));
         ELSIF IN_CPNY_ID IN ('SPC_SH','SPC_NJ','SPC_HZ') THEN 
           SELECT COUNT(1)
            INTO OUT_COUNT
            FROM AR_SHOP_SHIFT_SH AR, HR_EMP_HISTORY_STATUS HR
           WHERE AR.PERSON_ID = HR.PERSON_ID
             AND HR.CPNY_ID = IN_CPNY_ID
             AND HR.DEPTNO IS NOT NULL
             AND HR.EMPID NOT LIKE '111111%'
             AND AR.AR_DATE_STR = IN_DATE_STR
             AND HR.DATE_STR = IN_DATE_STR
             AND POST_FAMILY IN ('14015815', '14015816')
             AND get_shop_name(HR.DEPTNO, 'zh') = IN_DEPT_NAME
             AND ((ITEM_NO IS NULL AND CONFIRM_ITEM_NO IS NULL AND
                 FINAL_CONFIRM_ITEM_NO IS NULL) OR
                 (ITEM_NO = '141443' AND CONFIRM_ITEM_NO = '141443' AND
                 FINAL_CONFIRM_ITEM_NO = '141443'));
          END IF ;
      END IF;
  ELSE
    IF IN_TYPE = 'ZS' THEN
        SELECT COUNT(1)
          INTO OUT_COUNT
          FROM HR_EMP_HISTORY_STATUS HR
         WHERE CPNY_ID = IN_CPNY_ID
         AND HR.EMPID NOT LIKE '111111%'
         AND HR.DEPTNO IS NOT NULL
           AND HR.DATE_STR = IN_DATE_STR
           AND POST_FAMILY IN ('14015815', '14015816');
      ELSIF IN_TYPE = 'WZ' THEN
        IF IN_CPNY_ID IN ('HTSV','SPC_DL','HAE') THEN 
          SELECT COUNT(1)
            INTO OUT_COUNT
            FROM AR_SHOP_SHIFT AR, HR_EMP_HISTORY_STATUS HR
           WHERE AR.PERSON_ID = HR.PERSON_ID
             AND HR.CPNY_ID = IN_CPNY_ID
             AND HR.DEPTNO IS NOT NULL
             AND AR.AR_DATE_STR = IN_DATE_STR
             AND HR.DATE_STR = IN_DATE_STR
             AND POST_FAMILY IN ('14015815', '14015816')
             AND ((ITEM_NO IS NULL AND CONFIRM_ITEM_NO IS NULL AND
                 FINAL_CONFIRM_ITEM_NO IS NULL) OR
                 (ITEM_NO = '141443' AND CONFIRM_ITEM_NO = '141443' AND
                 FINAL_CONFIRM_ITEM_NO = '141443'));
         ELSIF IN_CPNY_ID IN ('SPC_SH','SPC_NJ','SPC_HZ') THEN 
           SELECT COUNT(1)
            INTO OUT_COUNT
            FROM AR_SHOP_SHIFT_SH AR, HR_EMP_HISTORY_STATUS HR
           WHERE AR.PERSON_ID = HR.PERSON_ID
             AND HR.CPNY_ID = IN_CPNY_ID
             AND HR.DEPTNO IS NOT NULL
             AND HR.EMPID NOT LIKE '111111%'
             AND AR.AR_DATE_STR = IN_DATE_STR
             AND HR.DATE_STR = IN_DATE_STR
             AND POST_FAMILY IN ('14015815', '14015816')
             AND ((ITEM_NO IS NULL AND CONFIRM_ITEM_NO IS NULL AND
                 FINAL_CONFIRM_ITEM_NO IS NULL) OR
                 (ITEM_NO = '141443' AND CONFIRM_ITEM_NO = '141443' AND
                 FINAL_CONFIRM_ITEM_NO = '141443'));
          END IF ;
      END IF;
    END IF;
  return(OUT_COUNT);
end AR_GET_SHOP_DETAIL;
/

