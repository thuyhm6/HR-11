CREATE OR REPLACE PROCEDURE "PA_SALARY_TRANSFER_CHECK" (V_PA_MONTH_STR   VARCHAR2,
                                         V_OBJECT         VARCHAR2,
                                         P_JOB_FLAG        VARCHAR2,
                                         IN_DEPTNO        VARCHAR2, --部门/大区
                                         V_OUTPUT_STR     OUT VARCHAR2)
  AUTHID CURRENT_USER IS
  --- 财务预提检查是否已经传送   财务传送页面调用  by:wangqiang
 TYPE ref_cursor_type IS REF CURSOR;  --
  str1                  NUMBER;
  str2                 NUMBER;
  str3                 NUMBER;

   STR                 VARCHAR2(3000);
   usrs ref_cursor_type;
  VAR_DEPT_NO            VARCHAR2(100) := REPLACE(IN_DEPTNO, '!', ',');




BEGIN

     IF V_OBJECT = 'caiwu'  THEN
         SELECT COUNT(*) INTO str1 FROM CHECK_PATRANSFER
          WHERE PA_MONTH=V_PA_MONTH_STR
          AND EMP_TYPE =P_JOB_FLAG
          AND PAY_AREA_CD=IN_DEPTNO;

     IF  str1 >0 THEN

            V_OUTPUT_STR :='已传送';
            ELSE
            V_OUTPUT_STR :='未传送';
            END IF;

     ELSIF V_OBJECT = 'yingyeyuan' OR V_OBJECT = 'cuxiaoyuan'  THEN

            SELECT COUNT(*) INTO str1 FROM check_patransfer WHERE PA_MONTH=V_PA_MONTH_STR AND
            EMP_TYPE =P_JOB_FLAG AND PAY_AREA_CD=IN_DEPTNO;

            IF  str1 >0 THEN

            V_OUTPUT_STR :='已传送';
            ELSE
            V_OUTPUT_STR :='未传送';
            END IF;


     ELSE



     V_OUTPUT_STR :='未传送';

     END IF;




END;
/

