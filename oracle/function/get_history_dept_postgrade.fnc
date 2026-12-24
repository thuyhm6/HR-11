CREATE OR REPLACE FUNCTION "GET_HISTORY_DEPT_POSTGRADE" (
   IN_PERSONID      VARCHAR2,
   IN_AR_DATE_STR       VARCHAR2,
   IN_FLAG       NUMBER
)
   RETURN VARCHAR
IS
   VAR_DEPT_NO   VARCHAR(40);
   VAR_POSTGRADE_NO   VARCHAR(40);
   VAR_RETURN_NO   VARCHAR(40);
/******************************************************************************
   获取员工历史某一天的职级或者部门 IN_FLAG:1 部门 2职级
******************************************************************************/
BEGIN
    SELECT  MAX(HEI.DEPTNO),MAX(HEI.POST_GRADE_NO) INTO VAR_DEPT_NO,VAR_POSTGRADE_NO
                FROM HR_EXPERIENCE_INSIDE HEI
                WHERE HEI.PERSON_ID = IN_PERSONID
                AND ( HEI.PERSON_ID,HEI.START_DATE,HEI.CREATE_DATE )=(
                SELECT AA.PERSON_ID,AA.START_DATE,AA.CREATE_DATE FROM
                (SELECT T.PERSON_ID,T.START_DATE,MAX(T.CREATE_DATE)CREATE_DATE
                FROM HR_EXPERIENCE_INSIDE T
                WHERE T.PERSON_ID = IN_PERSONID
                AND TO_CHAR(T.START_DATE,'YYYYMMDD') <= IN_AR_DATE_STR
                AND T.ACTIVITY = 1
                GROUP BY T.PERSON_ID,T.START_DATE
                ORDER BY T.START_DATE DESC)AA
                WHERE ROWNUM = 1);
   
   IF IN_FLAG = 1 THEN
     VAR_RETURN_NO := VAR_DEPT_NO ;
   ELSE
     VAR_RETURN_NO := VAR_POSTGRADE_NO ;
   END IF;

   RETURN VAR_RETURN_NO;
END ;
/

