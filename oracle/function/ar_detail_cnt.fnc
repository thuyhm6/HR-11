create or replace function AR_DETAIL_CNT(IN_DATE_STR VARCHAR2,
                                         IN_ITEM_NO VARCHAR2,
                                         IN_DEPTNO VARCHAR2,
                                         IN_CPNY_ID VARCHAR2) return VARCHAR2 is
  V_TOTAL VARCHAR2(30) ;
  /***********************************************
          北京人事日报表 
  **************************************************/
begin
  IF IN_ITEM_NO = '0' THEN 
    SELECT COUNT(1)
     INTO V_TOTAL
   FROM AR_DETAIL_HTSV
   WHERE AR_DATE_STR = IN_DATE_STR
    AND ITEM_NO IN (SELECT ITEM_NO FROM AR_ITEM WHERE ITEM_NO NOT IN ('141439','141454','141464','141456') AND ITEM_GROUP_CODE = '1431')
    AND DEPT_NO IN (SELECT HD.DEPTNO
					            FROM HR_DEPARTMENT HD
					           WHERE  HD.CPNY_ID = IN_CPNY_ID
					           START WITH HD.DEPTNO = IN_DEPTNO
					          CONNECT BY PRIOR HD.DEPTNO = HD.PARENT_DEPT_NO);
  ELSE 
   SELECT COUNT(1)
     INTO V_TOTAL
   FROM AR_DETAIL_HTSV
   WHERE AR_DATE_STR = IN_DATE_STR
    AND ITEM_NO = IN_ITEM_NO
    AND DEPT_NO IN (SELECT HD.DEPTNO
					            FROM HR_DEPARTMENT HD
					           WHERE  HD.CPNY_ID = IN_CPNY_ID
					           START WITH HD.DEPTNO = IN_DEPTNO
					          CONNECT BY PRIOR HD.DEPTNO = HD.PARENT_DEPT_NO);
  END IF ;
  return(V_TOTAL);
end AR_DETAIL_CNT;
/

