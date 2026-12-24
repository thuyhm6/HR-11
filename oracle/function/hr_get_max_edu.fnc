CREATE OR REPLACE FUNCTION "HR_GET_MAX_EDU" (IN_PERSON_ID  IN VARCHAR2,IN_LANGUAGE VARCHAR2 )
  RETURN VARCHAR2 IS
   /******************************************************************************
     NAME:
     PURPOSE:   最终学历

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2016/2/2     LT

  ******************************************************************************/
 OUT_NAME VARCHAR2(200);

BEGIN

 
 select DEGREE  INTO OUT_NAME  from (SELECT nvl(get_global_name(HH.DEGREE_CODE, IN_LANGUAGE),'无学') DEGREE
                       FROM HR_EDUCATION HH
                      WHERE HH.ACTIVITY = 1
                        AND HH.PERSON_ID = IN_PERSON_ID
                        order by nvl(hh.final_degree_whether, 'N') desc,
                               hh.end_date desc) where  rownum=1   ;



  RETURN OUT_NAME;

END HR_GET_MAX_EDU;
/

