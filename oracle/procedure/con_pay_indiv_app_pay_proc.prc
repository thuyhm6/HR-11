CREATE OR REPLACE PROCEDURE "CON_PAY_INDIV_APP_PAY_PROC" is
begin

    DELETE
      FROM CON_PAY_INDIV_APP_PAY
      WHERE APP_MON='201410';

 INSERT INTO CON_PAY_INDIV_APP_PAY
  SELECT y.subsd_cd,'201410',y.empno,y.gr_cd,y.pay_cd,y.paymnt_amt,SYSDATE,SYSDATE,'-1','Y',y.remk
     FROM PAY_INDIV_APP_PAY@DL_CHRSPROD Y
     WHERE Y.SUBSD_CD IN
     ('LGECH',
'LGECR',
'LGEHN',
'LGEHZ',
'LGEKS',
'LGEND',
'LGEPN',
'LGEQA',
'LGEQD',
'LGEQH',
'LGESY',
'LGETA',
'LGETR',
'LGEYT')
       AND Y.USE_YN='Y'
       and y.aprov_yn='Y'
       AND '201410' BETWEEN Y.APP_MON AND Y.EXPIR_MON
       and y.empno in (
         select distinct empno
           from pay_pay_hist@DL_CHRSPROD
           where subsd_cd in ('LGECH',
'LGECR',
'LGEHN',
'LGEHZ',
'LGEKS',
'LGEND',
'LGEPN',
'LGEQA',
'LGEQD',
'LGEQH',
'LGESY',
'LGETA',
'LGETR',
'LGEYT')
             and PAYMNT_MON='201410'
       )
      /* GROUP BY y.subsd_cd,y.empno,y.gr_cd,y.pay_cd
       ORDER BY y.subsd_cd,y.empno,y.gr_cd,y.pay_cd*/;
end CON_PAY_INDIV_APP_PAY_PROC;
/

