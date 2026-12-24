CREATE OR REPLACE PROCEDURE "AR_CREATE_DETAIL_NOTFIND141439" ( IN_CPNY_ID  VARCHAR2, V_RET IN OUT VARCHAR2)
-----------LGE 考勤读取 proc   考勤员别读取
 IS
  VAR_CPNY_ID    VARCHAR(10) := 'HAE'; --法人代码
    V_SEQ         VARCHAR(50);
  
    CURSOR CUR_EMP IS
        select APPLY_NO from ESS_CARD_APPLY_TB
            where affirm_flag = '14014308'
              and confirm_flag = '1'
              and ar_date_str between '2020/02/25' and '2020/03/24'
              and item_no = '14015448'
              and person_id in (select person_id from ar_detail_htsv where ar_date_str between '2020/02/25' and '2020/03/24'
              and item_no = '14015448');
  
  BEGIN
  
    DECLARE
      CUR_EMP_ROW CUR_EMP%ROWTYPE;
    BEGIN
      OPEN CUR_EMP;
      LOOP
        FETCH CUR_EMP
          INTO CUR_EMP_ROW;
        EXIT WHEN CUR_EMP%NOTFOUND;
        
        BEGIN
          
          V_SEQ := CUR_EMP_ROW.APPLY_NO;
          V_RET := 'OK';
          
         PKG_AFFIRM_EMAIL.PR_ATTENDANCEEX_CONFIRM(V_SEQ, '1', '', '35448253','1.1.1.1','HTSV', V_RET); 
           
         
        
        END;
      
      END LOOP;
    
      CLOSE CUR_EMP;
    EXCEPTION
      WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('--------- error-----------: ' ||  CUR_EMP_ROW.APPLY_NO);
        IF CUR_EMP%ISOPEN THEN
          CLOSE CUR_EMP;
        END IF;
      
    END;
  
    COMMIT;
  END;
/

