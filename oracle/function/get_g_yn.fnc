CREATE OR REPLACE FUNCTION "GET_G_YN" (
   in_peron_id         VARCHAR2,
   in_cpny_id           VARCHAR2
)
   RETURN VARCHAR
IS
   VAR_POSTGRADE   VARCHAR(20);

/******************************************************************************
   判断一个人是否为G值

******************************************************************************/
BEGIN




      BEGIN
       SELECT COUNT(*) INTO VAR_POSTGRADE
  FROM HR_EMPLOYEE HR
 WHERE HR.PERSON_ID = in_peron_id
   AND HR.POST_GRADE_NO IN ('GR73', 'GR72' ,'GR71',' GR53', 'GR52', 'GR51', 'GR42', 'GR41' ,'GR32', 'GR31',
                            'GR2', 'GR1', 'GG72', 'GG71', 'GG62' ,'GG61', 'GG52', 'GG51' ,'GG42' ,'GG41', 'GG32' ,
                            'GG31' ,'GG2', 'GG1' ,'GE72', 'GE71', 'GE62' ,'GE61', 'GE52', 'GE51', 'GE42', 'GE41',
                            'GE32' ,'GE31' ,'GE2', 'GE1' ,'GP72', 'GP71' ,'GP62', 'GP61', 'GP52', 'GP51', 'GP42'
                            ,'GP41', 'GP32' ,'GP31', 'GP2','GP1'
                            ) AND HR.CPNY_ID = in_cpny_id;
      END;
IF VAR_POSTGRADE >0  THEN
   RETURN 'Y';
   ELSE
    RETURN 'N';
   END IF;
END ;
/

