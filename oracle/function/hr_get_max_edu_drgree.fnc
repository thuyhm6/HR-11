CREATE OR REPLACE FUNCTION "HR_GET_MAX_EDU_DRGREE" (IN_PERSON_ID  IN VARCHAR2  )
  RETURN VARCHAR2 IS
   /******************************************************************************
     NAME:
     PURPOSE:   专业  （最终学历的专业）

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2016/2/2     LT

  ******************************************************************************/
 OUT_NAME VARCHAR2(200);

BEGIN

    SELECT   HEDU.SUBJECT  INTO OUT_NAME



    FROM HR_EDUCATION HEDU
    WHERE HEDU.PERSON_ID=IN_PERSON_ID
    AND HEDU.START_DATE =(
    SELECT MAX(HED.START_DATE)  FROM HR_EDUCATION HED
    WHERE HED.PERSON_ID=IN_PERSON_ID
    )  ;



  RETURN OUT_NAME;

END HR_GET_MAX_EDU_DRGREE;
/

