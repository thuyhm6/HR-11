create or replace procedure hr_deptDif_insert( IN_DEPT_DISTINGUISH          IN VARCHAR2,
                                              IN_CPNY_ID                   IN VARCHAR2,
                                              IN_CREATED_BY                IN VARCHAR2,
                                              IN_ORZ_DATE                  IN VARCHAR2  
                                              ) is
  /******************************************************************************
     NAME    :    -- HR_PERSONNEL_DAILY
     PURPOSE :    -- 部门区分  插入
     OUTPUT  :     null
     Author
     -----------------------------------------------------------------------
     LT  2015-12-29   initial
  ******************************************************************************/

 

  v_deptno                    VARCHAR2(200); --部门序号
  v_DEPT_DISTINGUISH_STANDARD VARCHAR2(200); --部门区分的选中
  v_DEPT_DIST_TWO             VARCHAR2(200); --津贴区分的选中
  v_DEPT_DIST_THREE   VARCHAR2(200); ----直间接区分的选中

  V_RESUME_NO_TUSE VARCHAR2(200);
  V_RESUME_NO_ORG  VARCHAR2(200);
  V_ORG_INFO_TUSE_SEQ     VARCHAR2(200);    

  --截取字符串  放入游标之中
  CURSOR CUS_dept IS
    select regexp_substr(IN_DEPT_DISTINGUISH, '[^,]+', 1, level) DEPTNO
      from dual
    connect by level <= length(IN_DEPT_DISTINGUISH) -
               length(replace(IN_DEPT_DISTINGUISH, ',')) + 1;

begin
   V_RESUME_NO_TUSE :='0';
  --先判断之前的此天创建的数据 是否是组织中最新的数据
  
  --先把这个东西的部门序号放入   
   SELECT  ORG_INFO_TUSE_SEQ.NEXTVAL INTO V_ORG_INFO_TUSE_SEQ FROM DUAL;
     

  select  pkg_resume_process.GET_HISTORY_RESUME_NO(IN_CPNY_ID, IN_ORZ_DATE) into V_RESUME_NO_ORG from dual ;
   
  
   select count(1)
    into V_RESUME_NO_TUSE
    FROM ORG_INFO_TUSE OIT
   WHERE OIT.RESUME_NO = V_RESUME_NO_ORG
    and  OIT.RESUME_NO is not null 
     AND ROWNUM = 1;                                                         

  --插入此次进行中的组织

  IF   V_RESUME_NO_TUSE=1 THEN
    FOR HR_ROW IN CUS_dept LOOP
    
      v_deptno := substr(HR_ROW.DEPTNO, 1, INSTR(HR_ROW.DEPTNO, '-') - 1);
    
      v_DEPT_DISTINGUISH_STANDARD := substr(HR_ROW.DEPTNO,
                                            INSTR(HR_ROW.DEPTNO, '-') + 1,
                                            INSTR(HR_ROW.DEPTNO, '-', 1, 2) -
                                            INSTR(HR_ROW.DEPTNO, '-') - 1);
     v_DEPT_DIST_TWO := substr(HR_ROW.DEPTNO,INSTR(HR_ROW.DEPTNO, '-', 1, 2)+ 1,
                                            INSTR(HR_ROW.DEPTNO, '-', 1, 3) -
                                            INSTR(HR_ROW.DEPTNO, '-', 1, 2) - 1);                                       
    
      v_DEPT_DIST_THREE := substr(HR_ROW.DEPTNO,
                                INSTR(HR_ROW.DEPTNO, '-', 1, 3) + 1,
                                200);
      --  更改
    
     update  ORG_INFO_TUSE set 
          
          DEPT_DISTINGUISH_STANDARD=v_DEPT_DISTINGUISH_STANDARD,
          DEPT_DISTINGUISH_STANDARD_TWO=v_DEPT_DIST_TWO,
          DEPT_DISTINGUISH_THREE=v_DEPT_DIST_THREE
          
         where RESUME_NO=V_RESUME_NO_ORG
         and DEPTNO=v_deptno
         ;
    
    END LOOP;
  else
    FOR HR_ROW IN CUS_dept LOOP
    
       v_deptno := substr(HR_ROW.DEPTNO, 1, INSTR(HR_ROW.DEPTNO, '-') - 1);
    
      v_DEPT_DISTINGUISH_STANDARD := substr(HR_ROW.DEPTNO,
                                            INSTR(HR_ROW.DEPTNO, '-') + 1,
                                            INSTR(HR_ROW.DEPTNO, '-', 1, 2) -
                                            INSTR(HR_ROW.DEPTNO, '-') - 1);
     v_DEPT_DIST_TWO := substr(HR_ROW.DEPTNO,INSTR(HR_ROW.DEPTNO, '-', 1, 2)+ 1,
                                            INSTR(HR_ROW.DEPTNO, '-', 1, 3) -
                                            INSTR(HR_ROW.DEPTNO, '-', 1, 2) - 1);                                       
    
      v_DEPT_DIST_THREE := substr(HR_ROW.DEPTNO,
                                INSTR(HR_ROW.DEPTNO, '-', 1, 3) + 1,
                                200);
      --  插入
    
      INSERT INTO ORG_INFO_TUSE
        (TUSE_NO,
         DEPTNO,
         CREATE_DATE,
         CREATED_BY,
         DEPT_DISTINGUISH_STANDARD,
         CPNY_ID,
         TUSE_DATE,
         DEPT_DISTINGUISH_STANDARD_TWO,
         DEPT_DISTINGUISH_THREE,
         RESUME_NO)
      VALUES
        (V_ORG_INFO_TUSE_SEQ,
         v_deptno,
         SYSDATE,
         IN_CREATED_BY,
         v_DEPT_DISTINGUISH_STANDARD,
         IN_CPNY_ID,
         IN_ORZ_DATE,
         v_DEPT_DIST_TWO,
         v_DEPT_DIST_THREE,
         V_RESUME_NO_ORG);
    
    END LOOP;
  END IF;
  COMMIT;
  --UPDATE 符合选择的部门区分

END hr_deptDif_insert;
/

