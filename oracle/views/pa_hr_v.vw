CREATE OR REPLACE FORCE VIEW PA_HR_V AS
SELECT HRE.PERSON_ID,
       --社编
       HRE.EMPID,
       --姓名
       HRE.LOCAL_NAME,
       --公司代码
       HRE.CPNY_ID,
       --部门号
       HRE.DEPTNO,
       --部门名称
       get_dept_name(HRE.DEPTNO,'en') DEPT_NAME,
       --入社日期
       HRE.DATE_STARTED,
       --退社日期
       HRE.DATE_LEFT,
       --职级
       HRE.POST_GRADE_NO,
       get_global_name(HRE.POST_GRADE_NO,'en')POST_GRADE,
       --职群
       HRE.POST_FAMILY POST_FAMILY_NO,
       get_global_name(HRE.POST_FAMILY,'en')POST_FAMILY,
       --国籍
       hrp.nationality_code,
       get_global_name(nationality_code,'en') NATIONALITY_NAME,
       --任期类型
       HRE.EMP_OFFICE,
       --任期名称
       get_global_name(EMP_OFFICE,'en') EMP_OFFICE_NAME,
       HRE.POSITION,
       --任期名称
       get_global_name(POSITION,'en') POSITION_N,
       --员工类型NO
       HRE.EMP_TYPE_CODE,
       get_global_name(HRE.EMP_TYPE_CODE,'en')EMP_TYPE_NAME,--员工类型
       --转正日期
       HRE.END_PROBATION_DATE,
       (SELECT MAX(PEA.ACCOUNT_NO) FROM PA_EMP_ACCOUNT PEA
               WHERE PEA.PERSON_ID = HRE.PERSON_ID AND PEA.ACTIVITY=1) ACCOUNT_NO,
       (SELECT MAX(get_global_name(PEA.ACCOUNT_TYPE, 'en')) FROM PA_EMP_ACCOUNT PEA
               WHERE PEA.PERSON_ID = HRE.PERSON_ID AND PEA.ACTIVITY=1) BANK_NAME,
       (SELECT MAX(PEA.SECURITY_NO) FROM PA_EMP_ACCOUNT PEA
               WHERE PEA.PERSON_ID = HRE.PERSON_ID AND PEA.ACTIVITY=1) SOCIAL_INSURANCE_NO,
       --职责
       HRE.Position_no POSITION_NO,
       get_global_name(HRE.Position_NO,'en') POSITION_NAME,
       HRE.PAY_STEP_NO PAY_STEP_NO,     --薪资等级NO
       get_global_name(HRE.PAY_STEP_NO,'en') PAY_STEP_NM,--薪资等级
       HRD.ORDER_NO DEPT_ORDERNO
  FROM HR_EMPLOYEE HRE,
       HR_PERSONAL_INFO    HRP,
       HR_DEPARTMENT HRD
 WHERE HRE.PERSON_ID = HRP.PERSON_ID(+)
   AND HRE.DEPTNO = HRD.DEPTID(+)
   AND HRE.Empid NOT LIKE '11111%'
;

