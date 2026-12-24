CREATE OR REPLACE FORCE VIEW HR_DEPT_TREE_V AS
SELECT D.DEPTNO,
       DEPT_LEVEL,
       MANAGER_EMP_ID   AS MANAGER_ID,
       D.PARENT_DEPT_NO,
       D.ORG_NAME_ENG,
       D.ORG_NAME_LOCAL,
       D.CPNY_ID,
       D.WORK_AREA,
       D.ORDERNO,
       ROWNUM           AS DEPTORDER,
       D.DATE_ENDED,
       'Y' USE_YN,
       D.DEPT_TYPE,
       GET_CODE_NAME(D.DEPT_TYPE,'zh') DEPT_TYPE_NAME,
                 decode(GET_CODE_NAME(D.DEPT_TYPE,'zh'),'Company','/resources/images/dept/c_open.png'
                             ,'Team','/resources/images/dept/t_open.png'
                             ,'Group','/resources/images/dept/g_open.png'
                             ,'Part','/resources/images/dept/p_open.png'
                             ,'Sub-part','/resources/images/dept/s_open.png') ICONOPEN,
                 decode(GET_CODE_NAME(D.DEPT_TYPE,'zh'),'Company','/resources/images/dept/c_close.png'
                             ,'Team','/resources/images/dept/t_close.png'
                             ,'Group','/resources/images/dept/g_close.png'
                             ,'Part','/resources/images/dept/p_close.png'
                             ,'Sub-part','/resources/images/dept/s_close.png') ICONCLOSE,
		             decode(GET_CODE_NAME(D.DEPT_TYPE,'zh'),'Company','/resources/images/dept/c_close.png'
		             					  ,'Team','/resources/images/dept/t_close.png'
		             					  ,'Group','/resources/images/dept/g_close.png'
		             					  ,'Part','/resources/images/dept/p_close.png'
		             					  ,'Sub-part','/resources/images/dept/s_close.png') ICON
  FROM HR_DEPARTMENT D, HR_EMPLOYEE HRE
 WHERE MANAGER_EMP_ID = HRE.PERSON_ID(+)
 START WITH PARENT_DEPT_NO = '0'
CONNECT BY PRIOR D.DEPTNO = PARENT_DEPT_NO
 ORDER SIBLINGS BY D.ORDERNO, D.DEPT_LEVEL DESC, D.DEPTNO;

