CREATE OR REPLACE FUNCTION "GET_JOBTYPE_FLAG" ( v_subsd_cd IN VARCHAR2, v_empno IN VARCHAR2,v_employee_type VARCHAR2, v_fse_yn VARCHAR2, v_grade_type VARCHAR2, v_job_family VARCHAR2, v_job_detail  VARCHAR2, V_ASSIGNMENT_CATEGORY VARCHAR2) RETURN  VARCHAR2  IS
     str_return  VARCHAR2(10) := '211792';
/******************************************************************************
   NAME:       F_GetJOB_FLAG
   PURPOSE:

   REVISIONS:
   Ver        Date        Author           Description
   ---------  ----------  ---------------  ------------------------------------
   1.0        2014-8-5      WEIZHENGCHEN                1. Created this function.

   NOTES:

   Automatically available Auto Replace Keywords:
      Object Name:     GET_JOBTYPE_FLAG
      Sysdate:         2014-8-5
      Username:         (set in TOAD Options, Procedure Editor)
      Table Name:       (set in the "New PL/SQL Object" dialog)
  1	210835	S3	别定职
  2	210836	S2	现场职
  3	210837	S1	特聘职
  4	210854	R21	事务职
  5	210864	T41	家电经销商促销员
  6	210885	R35	CAC营业员
  7	210886	R34	CD-MNT营业员
  8	210887	R33	CD-BTV营业员
  9	210888	R36	OnLine营业员
  10	210919	T81	情报通信PS
  11	210920	T82	情报通信EVENT
  12	210921	T83	情报通信H/C
  13	210922	T84	情报通信OTHER
  14	210467	R41	专门职
  15	210651	T9	情报通信经销商促销员
  16	210711	T8	情报通讯促销员
  17	210741	T10	LGESH劳务工
  18	210745	T11	劳务工1
  19	216172	R37	营业职(国美)
  20	216173	R38	营业职(苏宁)
  21	216174	R39	营业职(RESS有债权)
  22	216175	R30	营业职(兼职)
  23	211292	T6	临时职
  24	211306	R31	IT营业
  25	211307	R32	情报通信营业
  26	211791	R1	FSE
  27	211792	R2	管理职
  28	211793	R3	营业职(RESS无债权)
  29	211794	R4	技能职
  30	211795	R5	SVC
  31	211796	R6	讲师
  32	211797	R7	Shop Leader
  33	211798	R8	EVENT
  34	211799	R9	研究职
  35	211800	R10	驾驶职
  36	211801	T1	劳务工
  37	211802	T2	特殊职
  38	211803	T3	实习生
  39	211804	T4	一般家电促销员
  40	211805	T5	其他
  41	211806	T7	保安职
******************************************************************************/
BEGIN
   IF v_subsd_cd ='LGECH' AND SUBSTR( v_empno , 1,1) ='Y' THEN
      str_return := '211804';
      RETURN  str_return ;
   END IF;

   IF v_fse_yn = 'Yes' THEN
        str_return := '211791';
   ELSE
      IF v_grade_type = 'Operator' THEN
         str_return := '211794';
     ELSE
        IF (v_job_family = 'Marketing' And  v_job_detail = 'Sales support') Or (v_job_family = 'Marketing' And  v_job_detail = 'Supporting') THEN
          str_return := '211792';
       Else
         If (v_job_family = 'Marketing') or (v_job_family = 'Sales ' and INSTR(v_job_detail,'Sales',1)>0 )   Then
           str_return := '211793';
         Else
           IF v_job_detail = 'Customer Service' THEN
             str_return := '211795';

         ELSE
                  SELECT DECODE(nvl(V_ASSIGNMENT_CATEGORY,v_employee_type),
                                'O/S Operator', '211801',
                      'Specialist',   '211802',
                      'Student',      '211803',
                      'Promoter',     '211804',/*decode(length(GET_PROMOTER_PAY_AREA(v_org_id)),3,'211804',5,'210711'),--因为GHRS只能给传Promoter,因而用GET_PROMOTER_PAY_AREA取出job_tp*/
                      'others',       '211805',
                      'Instructor',   '211796',
                      'PS',           '211797',
                      'EVENT',        '211798',
                         '211792')
                INTO str_return
                FROM dual ;
         END IF;
        END IF;
      END IF;
     END IF;
   END IF;

   IF v_employee_type = 'Promoter' OR v_employee_type = 'Temporary' THEN
          str_return := '211804';
   END IF;

   RETURN  str_return ;

END GET_JOBTYPE_FLAG;
/

