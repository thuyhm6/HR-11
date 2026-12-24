CREATE OR REPLACE FUNCTION "GET_PERSONID_FOR_AFFIRMLIST" (IN_APPLY_PERSON_ID   VARCHAR2,
                                            IN_ADMIN_ID     VARCHAR2,
                                           IN_CPNY_ID      VARCHAR2)
  RETURN NUMBER IS
  VAR_RETURN_PERSON_ID          VARCHAR2(10) := IN_APPLY_PERSON_ID;
  VAR_EMP_TYPE_CODE             VARCHAR2(10);
  /******************************************************************************
     NAME:       GET_PERSONID_FOR_AFFIRMLIST
     PURPOSE:    获取审批线person_Id，促销员的取申请者的审批线

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        12/26/2014   WEIZHENGCHEN       1. Created this function.

  ******************************************************************************/
BEGIN
  BEGIN
    IF IN_CPNY_ID = 'LGECH' THEN
     --获取当前考勤月
     SELECT B.JOBTYPE_GROUP_NO
       INTO VAR_EMP_TYPE_CODE
        FROM HR_EMPLOYEE A,
             HR_JOB_TYPE_SETUP B
       WHERE A.CPNY_ID = B.CPNY_ID(+)
         AND A.EMP_TYPE_CODE = B.JOBTYPE_NO(+)
         AND A.PERSON_ID = IN_APPLY_PERSON_ID;
     IF VAR_EMP_TYPE_CODE = '211814' THEN
       VAR_RETURN_PERSON_ID := IN_ADMIN_ID;
     END IF;
    END IF;
  EXCEPTION
     WHEN OTHERS
      THEN
       VAR_RETURN_PERSON_ID := IN_APPLY_PERSON_ID;
  END;
  RETURN VAR_RETURN_PERSON_ID;
END ;
/

