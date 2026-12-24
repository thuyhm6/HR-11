CREATE OR REPLACE FUNCTION "F_GET_PR_INFO_MASKING" (masking_id in varchar2, masking_cd in varchar2, masking_type in varchar2) return varchar2 is
-- masking_id 传隐私报表配置表里的menu_id， masking_cd 是传要处理的字段，masking_type 传要处理的字段类型，是身份证还是，手机号，还是银行卡
  resString varchar2(100);
  dealFlag varchar2(1);

BEGIN

  resString := masking_cd;
  dealFlag := '';

  /*处理SSN*/--身份证
  IF 'SSN' = masking_type THEN
     Select SSN Into dealFlag from security_management where menu_id=masking_id and USE_YN='Y';
     IF dealFlag = 'Y' THEN
        IF length(masking_cd) >= 1 and length(masking_cd) <= 14 THEN
           Select substr(masking_cd,0,length(masking_cd)-4)||'****' Into resString from security_management where menu_id=masking_id and USE_YN='Y';
        ELSIF length(masking_cd) >= 15 and length(masking_cd) <= 16 THEN
           Select substr(masking_cd,0,10)||translate(lpad(' ',length(masking_cd)-10,'*'),' ','*') Into resString from security_management where menu_id=masking_id and USE_YN='Y';
        ELSIF length(masking_cd) > 16 THEN
          Select substr(masking_cd,0,4)||'******'||substr(masking_cd,11) Into resString from security_management where menu_id=masking_id and USE_YN='Y';
        END IF;
     END IF;
  END IF;

  /*处理TEL_NO*/--手机号
  IF 'TEL_NO' = masking_type THEN
     Select TEL_NO Into dealFlag from security_management where menu_id=masking_id and USE_YN='Y';
     IF dealFlag = 'Y' THEN
        IF length(masking_cd) >= 1 and length(masking_cd) <= 7 THEN
           Select substr(masking_cd,0,3)||translate(lpad(' ',length(masking_cd)-3,'*'),' ','*') Into resString from security_management where menu_id=masking_id and USE_YN='Y';
        ELSIF length(masking_cd) > 7 THEN
           Select substr(masking_cd,0,12)||'****'||substr(masking_cd,8) Into resString from security_management where menu_id=masking_id and USE_YN='Y';
        END IF;
     END IF;
  END IF;

  /*处理BANK_ACCT_NO*/--银行卡号
  IF 'BANK_ACCT_NO' = masking_type THEN
     Select BANK_ACCT_NO Into dealFlag from security_management where menu_id=masking_id and USE_YN='Y';
     IF dealFlag = 'Y' THEN
        IF length(masking_cd) >= 1 and length(masking_cd) <= 10 THEN
           Select substr(masking_cd,0,4)||translate(lpad(' ',length(masking_cd)-4,'*'),' ','*') Into resString from security_management where menu_id=masking_id and USE_YN='Y';
        ELSIF length(masking_cd) > 10 THEN
           Select substr(masking_cd,0,13)||'******' Into resString from security_management where menu_id=masking_id and USE_YN='Y';
        END IF;
     END IF;
  END IF;

  /*处理EXPNS_BANK_CD*/--数据库无数据暂时不用
  IF 'EXPNS_BANK_CD' = masking_type THEN
     Select EXPNS_BANK_CD Into dealFlag from security_management where menu_id=masking_id and USE_YN='Y';
     IF dealFlag = 'Y' THEN
        IF length(masking_cd) >= 1 and length(masking_cd) <= 10 THEN
           Select substr(masking_cd,0,4)||translate(lpad(' ',length(masking_cd)-4,'*'),' ','*') Into resString from security_management where menu_id=masking_id and USE_YN='Y';
        ELSIF length(masking_cd) > 10 THEN
           Select substr(masking_cd,0,4)||'******'||substr(masking_cd,11) Into resString from security_management where menu_id=masking_id and USE_YN='Y';
        END IF;
     END IF;
  END IF;

  RETURN resString;

       /*runStr varchar2(5000);
         Select substr(masking_cd,0,6)||translate(substr(masking_cd,7,12),'0123456789','**********') Into resString from dual;
         Select substr(masking_cd,0,3)||translate(substr(masking_cd,4,5),'0123456789','**********') Into resString from dual;
         Select substr(masking_cd,0,4)||translate(substr(masking_cd,5,8),'0123456789','**********') Into resString from dual;
         Select substr(masking_cd,0,6)||replace(masking_cd,substr(masking_cd,7),'********') Into resString from dual;
         \*处理masking_type*\
         IF 'SSN' = masking_line THEN
            masking_type := 'ssn';
         ELSIF 'TEL' = masking_line THEN
            masking_type := 'tel';
         ELSIF 'BANK_NO' = masking_line or 'BANK_CD' = masking_line THEN
            masking_type := 'bank';
         END IF;
         RETURN masking_type||masking_id||resString||length(masking_cd)||masking_cd;
         DBMS_OUTPUT.PUT_LINE(' '||resString||' '||length(resString)||' ');*/

END F_GET_PR_INFO_MASKING;
/

