CREATE OR REPLACE FORCE VIEW HR_EMPLOYEE_V AS
SELECT HRE.EMPID,
       HRE.CHINESE_PINYIN,
       HRE.ENGLISH_NAME,
       --在职状态
       HRE.EMP_OFFICE,
       -- 职位
       HRE.POSITION_NO,
       -- 职责
       HRE.DUTY_NO,
       -- 职务 职级名称
       HRE.POST_NO,
       -- GGS职级
       HRE.POST_GRADE_NO,
       --员工状态ID old
       HRE.STATUS_CODE,
       --初次入社日期
       HRE.DATE_STARTED,
       --退社日期
       HRE.DATE_LEFT,
       --转正日期
       HRE.END_PROBATION_DATE,
       TO_DATE(TO_CHAR(HRE.CREATE_DATE, 'YYYY-MM-DD'), 'YYYY-MM-DD') CREATE_DATE,
       HRE.CREATED_BY,
       HRE.UPDATE_DATE,
       HRE.UPDATED_BY,
       HRE.ACTIVITY,
       --员工类别 详细人力区分
       HRE.EMP_TYPE_CODE,
       --公司ID
       HRE.CPNY_ID,
       HRE.PERSON_ID,
       --部门号
       HRE.DEPTNO,
       GET_DEPT_NAME(HRE.DEPTNO, 'zh') DEPT_NAME,
       HRE.LOCAL_NAME,
       -- 工作地
       HRE.WORK_AREA,
       ---内工作年限
       ROUND(((NVL(HRE.DATE_LEFT, SYSDATE) - HRE.DATE_STARTED) / 365), 1) INNER_WORK_YEAR
  FROM HR_EMPLOYEE HRE
;

