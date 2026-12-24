CREATE OR REPLACE PROCEDURE "SY_SYNC_ORGANIZATION_INFO" IS
V_RET INT := 0;

OUT_STR VARCHAR2(50);
  BEGIN

  begin

  OUT_STR := '操作成功';
  SELECT COUNT(1)
         INTO V_RET
         FROM XGINF_ORGANIZATION_IF
         WHERE  NVL(TRANSFER_FLAG, 'N') = 'N'
         AND    ATTRIBUTE1 = 'HR';   --具体判断条件还未确定  &&

  IF V_RET < 1 THEN
    OUT_STR := '没有需要更新的信息';
  END IF;
  END;

     BEGIN
      UPDATE XGINF_ORGANIZATION_IF
      SET    TRANSFER_FLAG = '0'
      WHERE  NVL(TRANSFER_FLAG, 'N') = 'N'
      AND    ATTRIBUTE1 = 'HR';
    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        OUT_STR := '操作失败';
  END;
  --修改部门信息表
    BEGIN
      UPDATE HR_DEPARTMENT D
      SET  (ORG_NAME_ENG,
            ORG_NAME_LOCAL,
            DATE_CREATED,
            DATE_ENDED,
            ORG_TYPE,
            DEPT_LEVEL,
            G_PARENT_DEPT_NO,
            PARENT_DEPT_NAME,
            MANAGER_EMP_ID,
            MISSION,
            ROLE,
            ACC_DIV_CODE,
            ACC_ORG_CODE,
            ACC_ORG_USE_YN,
            ACC_ORG_TYPE,
            ACC_ORG_DIRTLY_STYLE,
            ACC_ORG_EXP_TYPE,
            ACC_FA_EXP_TYPE,
            LOCATION_NAME,
            OPERATION_ID,
            WORK_AREA,
            ADDRESS_LINE,
            ADDRESS_POSTAL,
            UPDATE_DATE,
            UPDATED_BY,
            USE_YN,
            ACTIVITY) =
             (SELECT ORG_NAME_ENG,
                   ORG_NAME_LOCAL,
                   ORG_START_DATE,
                   ORG_END_DATE,
                   ORG_TYPE,
                   DECODE(NVL(ORG_TYPE, 'Part'),
                            'Section',
                            '8',
                            'Unit',
                            '7',
                            'Part',
                            '6',
                            'Group',
                            '5',
                            'Department',
                            '4',
                            'Team',
                            '3',
                            'Overseas branch',
                            '3',
                            'Overseas others',
                            '3',
                            'Subsidiary (others)',
                            '3',
                            'Shil',
                            '3',
                            'Shil/Depart./Branch',
                            '3',
                            'Division',
                            '2',
                            'Sub/Team(/Lab)',
                            DECODE(SUBSIDIARY_CODE, 'LGECH', '3', '2'),
                            'Division/Lab(/Sub)',
                            DECODE(SUBSIDIARY_CODE,
                                   'LGETA',
                                   '1',
                                   'LGECR',
                                   '1',
                                   'LGEHZ',
                                   '1',
                                   'LGENP',
                                   '1',
                                   'LGEQA',
                                   '1',
                                   'LGEQD',
                                   '1',
                                   'LGEKS',
                                    DECODE(ORGANIZATION_ID, '106175', '1', '2'),
                                   'LGESH',
                                    DECODE(ORGANIZATION_ID, '106181', '1', '2'),
                                   'LGEYT',
                                   '1',
                                   'LGEND',
                                   DECODE(P.ORGANIZATION_ID,
                                          '206179',
                                          '1',
                                          '2'),
                                   'LGETR',
                                   DECODE(P.ORGANIZATION_ID,
                                          '106184',
                                          '1',
                                          '2'),
                                   '2'), --modify guwq 2011.03.08 LGEND法人也做同样处理   'Division/Lab(/Sub)' ,DECODE(SUBSIDIARY_CODE,'LGETA','1','LGEND','1','2'),
                            'Company/Division/C-level',
                            '1',
                            'CEO',
                            '1',
                            'Joint venture (production )',
                            '1',
                            'Regional HQ',
                            '1',
                            --2012.01.20  ADD guwq  begin
                            'Company/C-level',
                            '1',
                            'Group/Center/Lab/Sub',
                            '1', --2012.01.20  ADD guwq  end
                            'Joint venture (production)',
                            '1',
                            'Subsidiary (production)',
                            '1',
                            'Group/Center/Lab/Sub',
                            DECODE(SUBSIDIARY_CODE, 'LGRCR', '1', '2')),
                   DECODE(ORGANIZATION_ID,
                            '106172',
                            '198659',
                            PARENT_ORG_ID), -- 106172研发中心的单独处理
                   SUBSTRB(PARENT_ORG_NAME, 1, 100),
                   ORG_MANAGER_NUMBER,
                   SUBSTRB(P.MISSION, 1, 400),
                   SUBSTRB(P.ROLE, 1, 400),
                   ACC_DIV_CODE,
                   ACC_ORG_CODE,
                   SUBSTR(ACC_ORG_USE_YN, 1, 1),
                   ACC_ORG_TYPE,
                   ACC_ORG_DIRTLY_STYLE,
                   ACC_ORG_EXP_TYPE,
                   ACC_FA_EXP_TYPE,
                   LOCATION_NAME,
                   ADDRESS_COUNTRY,
                   ADDRESS_CITY,
                   ADDRESS_LINE,
                   ADDRESS_POSTAL,
                   SYSDATE,
                   'GHRS',
                   DECODE(SIGN(NVL(P.ORG_END_DATE, SYSDATE) - SYSDATE),
                            -1,
                            'N',
                            'Y'),
                   1
              FROM XGINF_ORGANIZATION_IF P
             WHERE D.DEPTNO = P.ORGANIZATION_ID
               AND D.CPNY_ID = P.SUBSIDIARY_CODE
              )
      WHERE  (D.CPNY_ID, D.DEPTNO) IN (SELECT SUBSIDIARY_CODE, ORGANIZATION_ID
                                    FROM   XGINF_ORGANIZATION_IF
                                    WHERE  HEADER IN ('U', 'I')
                                    AND    TRANSFER_FLAG = '0'
                                  )
      AND D.USE_YN = 'Y'
      AND D.DEPTNO NOT IN(SELECT DEPTNO FROM HR_DEPARTMENT DN WHERE DN.DEPT_LEVEL = '2' AND DN.CPNY_ID = 'LGECH' AND DN.DEPT_TYPE = 'payarea'
                 OR DN.DEPTNO = '261350' OR DN.PARENT_DEPT_NO = '0');
    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        OUT_STR := '操作失败';
				DBMS_OUTPUT.PUT_LINE('UPDATE HR_DEPARTMENT失败!');
  END;

  --修改部门信息表
    BEGIN
      UPDATE HR_DEPARTMENT D
      SET  (ORG_NAME_ENG,
            ORG_NAME_LOCAL,
            DATE_CREATED,
            DATE_ENDED,
            ORG_TYPE,
            DEPT_LEVEL,
            G_PARENT_DEPT_NO,
            PARENT_DEPT_NAME,
            MANAGER_EMP_ID,
            MISSION,
            ROLE,
            ACC_DIV_CODE,
            ACC_ORG_CODE,
            ACC_ORG_USE_YN,
            ACC_ORG_TYPE,
            ACC_ORG_DIRTLY_STYLE,
            ACC_ORG_EXP_TYPE,
            ACC_FA_EXP_TYPE,
            LOCATION_NAME,
            OPERATION_ID,
            WORK_AREA,
            ADDRESS_LINE,
            ADDRESS_POSTAL,
            UPDATE_DATE,
            UPDATED_BY,
            USE_YN,
            ACTIVITY) =
             (SELECT ORG_NAME_ENG,
                   ORG_NAME_LOCAL,
                   ORG_START_DATE,
                   ORG_END_DATE,
                   ORG_TYPE,
                   2,
                   DECODE(ORGANIZATION_ID,
                            '106172',
                            '198659',
                            PARENT_ORG_ID),-- 106172研发中心的单独处理
                   SUBSTRB(PARENT_ORG_NAME, 1, 100),
                   ORG_MANAGER_NUMBER,
                   SUBSTRB(P.MISSION, 1, 400),
                   SUBSTRB(P.ROLE, 1, 400),
                   ACC_DIV_CODE,
                   ACC_ORG_CODE,
                   SUBSTR(ACC_ORG_USE_YN, 1, 1),
                   ACC_ORG_TYPE,
                   ACC_ORG_DIRTLY_STYLE,
                   ACC_ORG_EXP_TYPE,
                   ACC_FA_EXP_TYPE,
                   LOCATION_NAME,
                   ADDRESS_COUNTRY,
                   ADDRESS_CITY,
                   ADDRESS_LINE,
                   ADDRESS_POSTAL,
                   SYSDATE,
                   'GHRS',
                   DECODE(SIGN(NVL(P.ORG_END_DATE, SYSDATE) - SYSDATE),
                            -1,
                            'N',
                            'Y'),
                   1
              FROM XGINF_ORGANIZATION_IF P
             WHERE D.DEPTNO = P.ORGANIZATION_ID
               AND D.CPNY_ID = P.SUBSIDIARY_CODE)
      WHERE (CPNY_ID ,DEPTNO) IN(SELECT CPNY_ID,DEPTNO FROM HR_DEPARTMENT DN WHERE DN.DEPT_LEVEL = '2' AND DN.CPNY_ID = 'LGECH' AND DN.DEPT_TYPE = 'payarea'
                             AND DN.ORG_NAME_LOCAL <> 'HQ');
    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        OUT_STR := '操作失败';
				DBMS_OUTPUT.PUT_LINE('UPDATE HR_DEPARTMENT失败!');
  END;

--修改部门信息表除了LGECH
    BEGIN
      UPDATE HR_DEPARTMENT D
      SET D.PARENT_DEPT_NO =
             (SELECT P.PARENT_ORG_ID
              FROM XGINF_ORGANIZATION_IF P
             WHERE D.DEPTNO = P.ORGANIZATION_ID
               AND D.CPNY_ID = P.SUBSIDIARY_CODE)
      WHERE D.CPNY_ID <> 'LGECH'
        AND D.UPDATE_DATE > SYSDATE - 1 / 24
        AND D.PARENT_DEPT_NO <> '0';
    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        OUT_STR := '操作失败';
			DBMS_OUTPUT.PUT_LINE('UPDATE HR_DEPARTMENT失败!');
  END;

  BEGIN
     UPDATE HR_DEPARTMENT D
      SET  D.PARENT_DEPT_NO = '261350'
      WHERE D.DEPTNO NOT IN(SELECT DEPTNO FROM HR_DEPARTMENT DN WHERE DN.DEPT_LEVEL = '2' AND DN.CPNY_ID = 'LGECH' AND DN.DEPT_TYPE = 'payarea'
                 OR DN.DEPTNO = '261350')
      AND D.PARENT_DEPT_NO = '198659';
     EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        OUT_STR := '操作失败';
				DBMS_OUTPUT.PUT_LINE('UPDATE HR_DEPARTMENT失败!');
  END;

  BEGIN
     UPDATE HR_DEPARTMENT D
      SET  D.PARENT_DEPT_NO = 0
      WHERE D.DEPTNO IN (SELECT M.DEPTNO FROM HR_DEPARTMENT M WHERE M.DEPT_LEVEL = '1' AND M.PARENT_DEPT_NO = '' AND M.USE_YN = 'Y');

     EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        OUT_STR := '操作失败';
				DBMS_OUTPUT.PUT_LINE('UPDATE HR_DEPARTMENT失败!');
  END;

    BEGIN
      INSERT INTO HR_DEPARTMENT
      (DEPTID,
       CPNY_ID,
       ORG_NAME_ENG,
       ORG_NAME_LOCAL,
       DEPT_LEVEL,
       DATE_CREATED,
       DATE_ENDED,
       ORG_TYPE,
       G_PARENT_DEPT_NO,
       PARENT_DEPT_NO,
       PARENT_DEPT_NAME,
       MANAGER_EMP_ID,
       MISSION,
       ROLE,
       ACC_DIV_CODE,
       ACC_ORG_CODE,
       ACC_ORG_USE_YN,
       ACC_ORG_TYPE,
       ACC_ORG_DIRTLY_STYLE,
       ACC_ORG_EXP_TYPE,
       ACC_FA_EXP_TYPE,
       LOCATION_NAME,
       OPERATION_ID,
       WORK_AREA,
       ADDRESS_LINE,
       ADDRESS_POSTAL,
       CREATE_DATE,
       CREATED_BY,
       UPDATE_DATE,
       ACTIVITY,
       USE_YN,
       DEPTNO)
        SELECT ORGANIZATION_ID,
             SUBSIDIARY_CODE,
             ORG_NAME_ENG,
             ORG_NAME_LOCAL,
             DECODE(NVL(ORG_TYPE, 'Part'),
                      'Section',
                      '8',
                      'Unit',
                      '7',
                      'Part',
                      '6',
                      'Group',
                      '5',
                      'Department',
                      '4',
                      'Team',
                      '3',
                      'Overseas branch',
                      '3',
                      'Overseas others',
                      '3',
                      'Subsidiary (others)',
                      '3',
                      'Shil',
                      '3',
                      'Shil/Depart./Branch',
                      '3',
                      'Division',
                      '2',
                      'Sub/Team(/Lab)',
                      DECODE(SUBSIDIARY_CODE, 'LGECH', '3', '2'),
                      'Division/Lab(/Sub)',
                      DECODE(SUBSIDIARY_CODE,
                             'LGETA',
                             '1',
                             'LGECR',
                             '1',
                             'LGEHZ',
                             '1',
                             'LGENP',
                             '1',
                             'LGEQA',
                             '1',
                             'LGEQD',
                             '1',
                             'LGESH',
                              DECODE(ORGANIZATION_ID, '106181', '1', '2'),
                             'LGEYT',
                             '1',
                             'LGEND',
                              DECODE(ORGANIZATION_ID, '206179', '1', '2'),
                             'LGEKS',
                              DECODE(ORGANIZATION_ID, '106175', '1', '2'),
                             'LGETR',
                             DECODE(ORGANIZATION_ID, '106184', '1', '2'),
                             '2'), --modify guwq 2011.4.18  'Division/Lab(/Sub)' ,'2',
                      'Company/Division/C-level',
                      '1',
                      'CEO',
                      '1',
                      --2012.01.20  ADD guwq  begin
                      'Company/C-level',
                      '1',
                      'Group/Center/Lab/Sub',
                      '1', --2012.01.20  ADD guwq  end
                      'Joint venture (production )',
                      '1',
                      'Regional HQ',
                      '1',
                      'Joint venture (production)',
                      '1',
                      'Subsidiary (production)',
                      '1'),
             ORG_START_DATE,
             ORG_END_DATE,
             ORG_TYPE,
             PARENT_ORG_ID,
             PARENT_ORG_ID,
             SUBSTR(PARENT_ORG_NAME, 1, 100),
             ORG_MANAGER_NUMBER,
             SUBSTR(MISSION, 1, 400),
             SUBSTR(ROLE, 1, 400),
             ACC_DIV_CODE,
             ACC_ORG_CODE,
             SUBSTR(ACC_ORG_USE_YN, 1, 1),
             ACC_ORG_TYPE,
             ACC_ORG_DIRTLY_STYLE,
             ACC_ORG_EXP_TYPE,
             ACC_FA_EXP_TYPE,
             LOCATION_NAME,
             ADDRESS_COUNTRY,
             ADDRESS_CITY,
             ADDRESS_LINE,
             ADDRESS_POSTAL,
             SYSDATE,
             'GHRS',
             SYSDATE,
             1,
             DECODE(SIGN(NVL(ORG_END_DATE, SYSDATE) - SYSDATE),
                      -1,
                      'N',
                      'Y'),
             ORGANIZATION_ID
        FROM XGINF_ORGANIZATION_IF P
        WHERE  HEADER IN ('I', 'U')
        AND    TRANSFER_FLAG = '0'
        AND    P.SUBSIDIARY_CODE NOT IN ('LGENT','LGENP','LGESH')
        AND    (SUBSIDIARY_CODE, ORGANIZATION_ID) NOT IN
               (SELECT CPNY_ID, DEPTNO FROM HR_DEPARTMENT);
     EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('INSERT HR_DEPARTMENT失败!');
  END;

  --部门领导传过来都是EMPID统一修改成PERSON_ID
  BEGIN

     UPDATE HR_DEPARTMENT T
        SET T.MANAGER_EMP_ID = (SELECT ED.PERSON_ID FROM HR_EMPLOYEE ED
        WHERE T.MANAGER_EMP_ID = ED.EMPID AND T.CPNY_ID = ED.CPNY_ID)
        WHERE EXISTS (
              SELECT 1 FROM HR_EMPLOYEE HR
              WHERE HR.EMPID = T.MANAGER_EMP_ID
                AND HR.CPNY_ID = T.CPNY_ID
        ) AND T.MANAGER_EMP_ID IS NOT NULL;
     EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        OUT_STR := '操作失败';
				DBMS_OUTPUT.PUT_LINE('UPDATE HR_DEPARTMENT失败!');
  END;

  --删除旧的决裁线信息
  BEGIN

    DELETE FROM SY_AFFIRM_RELATION_TB TB WHERE TB.CPNY_ID = 'LGECH';
    DELETE FROM SY_AFFIRM_RELATION_TB TB WHERE TB.CPNY_ID = 'LGETA';
    DELETE FROM SY_AFFIRM_RELATION_TB TB WHERE TB.CPNY_ID = 'LGEHN';
    DELETE FROM SY_AFFIRM_RELATION_TB TB WHERE TB.CPNY_ID = 'LGEHZ';
    DELETE FROM SY_AFFIRM_RELATION_TB TB WHERE TB.CPNY_ID = 'LGEQA';
    DELETE FROM SY_AFFIRM_RELATION_TB TB WHERE TB.CPNY_ID = 'LGEQD';
    DELETE FROM SY_AFFIRM_RELATION_TB TB WHERE TB.CPNY_ID = 'LGEQH';
    DELETE FROM SY_AFFIRM_RELATION_TB TB WHERE TB.CPNY_ID = 'LGESY';
    DELETE FROM SY_AFFIRM_RELATION_TB TB WHERE TB.CPNY_ID = 'LGEYT';
    DELETE FROM SY_AFFIRM_RELATION_TB TB WHERE TB.CPNY_ID = 'LGECR';
    DELETE FROM SY_AFFIRM_RELATION_TB TB WHERE TB.CPNY_ID = 'LGETR';

     EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        OUT_STR := '操作失败';
				DBMS_OUTPUT.PUT_LINE('DELETE SY_AFFIRM_RELATION_TB失败!');
  END;

   --部门更新时间改为当前时间
  BEGIN

     UPDATE HR_DEPARTMENT DDT
        SET DDT.UPDATE_DATE = SYSDATE WHERE DDT.CPNY_ID = 'LGECH' AND DDT.USE_YN = 'Y';
        UPDATE HR_DEPARTMENT DDT
        SET DDT.UPDATE_DATE = SYSDATE WHERE DDT.CPNY_ID = 'LGETA' AND DDT.USE_YN = 'Y';
        UPDATE HR_DEPARTMENT DDT
        SET DDT.UPDATE_DATE = SYSDATE WHERE DDT.CPNY_ID = 'LGEHN' AND DDT.USE_YN = 'Y';
        UPDATE HR_DEPARTMENT DDT
        SET DDT.UPDATE_DATE = SYSDATE WHERE DDT.CPNY_ID = 'LGEHZ' AND DDT.USE_YN = 'Y';
        UPDATE HR_DEPARTMENT DDT
        SET DDT.UPDATE_DATE = SYSDATE WHERE DDT.CPNY_ID = 'LGEQA' AND DDT.USE_YN = 'Y';
        UPDATE HR_DEPARTMENT DDT
        SET DDT.UPDATE_DATE = SYSDATE WHERE DDT.CPNY_ID = 'LGEQD' AND DDT.USE_YN = 'Y';
        UPDATE HR_DEPARTMENT DDT
        SET DDT.UPDATE_DATE = SYSDATE WHERE DDT.CPNY_ID = 'LGEQH' AND DDT.USE_YN = 'Y';
        UPDATE HR_DEPARTMENT DDT
        SET DDT.UPDATE_DATE = SYSDATE WHERE DDT.CPNY_ID = 'LGESY' AND DDT.USE_YN = 'Y';
        UPDATE HR_DEPARTMENT DDT
        SET DDT.UPDATE_DATE = SYSDATE WHERE DDT.CPNY_ID = 'LGEYT' AND DDT.USE_YN = 'Y';
        UPDATE HR_DEPARTMENT DDT
        SET DDT.UPDATE_DATE = SYSDATE WHERE DDT.CPNY_ID = 'LGECR' AND DDT.USE_YN = 'Y';
        UPDATE HR_DEPARTMENT DDT
        SET DDT.UPDATE_DATE = SYSDATE WHERE DDT.CPNY_ID = 'LGETR' AND DDT.USE_YN = 'Y';
     EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        OUT_STR := '操作失败';
				DBMS_OUTPUT.PUT_LINE('UPDATE HR_DEPARTMENT失败!');
  END;

  -- 部门数据发生变化时重新生成决裁线
 BEGIN

    AR_CREATE_SHANGJI('LGECH');
    AR_CREATE_SHANGJI('LGETA');
    AR_CREATE_SHANGJI('LGEHN');
    AR_CREATE_SHANGJI('LGEHZ');
    AR_CREATE_SHANGJI('LGEKS');
    AR_CREATE_SHANGJI('LGEND');
    AR_CREATE_SHANGJI('LGEPN');
    AR_CREATE_SHANGJI('LGEQA');
    AR_CREATE_SHANGJI('LGEQD');
    AR_CREATE_SHANGJI('LGEQH');
    AR_CREATE_SHANGJI('LGESY');
    AR_CREATE_SHANGJI('LGETR');
    AR_CREATE_SHANGJI('LGEYT');
		AR_CREATE_SHANGJI('LGECR');
  END;

     --删除部门信息(待定)
  BEGIN
    UPDATE HR_DEPARTMENT D
       SET D.ACTIVITY = 0
     WHERE (D.CPNY_ID, D.DEPTNO) IN
           (SELECT P.SUBSIDIARY_CODE, P.ORGANIZATION_ID
              FROM XGINF_ORGANIZATION_IF P
             WHERE P.HEADER = 'D');
  EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        OUT_STR := '操作失败';
  END;


 --修改部门名称信息表

  BEGIN
    UPDATE HR_DEPARTMENT_NAME HD
       SET (CONTENT, CREATE_DATE, CREATED_BY, ACTIVITY) =
           (select NVL(ORG_NAME_LOCAL,ORG_NAME_ENG),SYSDATE,'GERP',1 from ( SELECT ORG_NAME_LOCAL,ORG_NAME_ENG,DEPTNO,
             ROW_NUMBER() OVER(PARTITION BY DEPTNO ORDER BY D.CREATE_DATE DESC) CN
              FROM HR_DEPARTMENT D) XX
             WHERE XX.DEPTNO = HD.DEPTNO
             AND CN = 1
             )where hd.language = 'zh';
 EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        OUT_STR := '操作失败';
				DBMS_OUTPUT.PUT_LINE('UPDATE HR_DEPARTMENT_NAME zh 失败!');
  END;

   BEGIN
    UPDATE HR_DEPARTMENT_NAME HD
       SET (CONTENT, CREATE_DATE, CREATED_BY, ACTIVITY) =
           ( select ORG_NAME_ENG,SYSDATE,'GERP',1 from ( SELECT ORG_NAME_ENG,DEPTNO,
             ROW_NUMBER() OVER(PARTITION BY DEPTNO ORDER BY D.CREATE_DATE DESC) CN
              FROM HR_DEPARTMENT D) XX
             WHERE XX.DEPTNO = HD.DEPTNO
             AND CN = 1
            ) where hd.language = 'en';
 EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        OUT_STR := '操作失败';
				DBMS_OUTPUT.PUT_LINE('UPDATE HR_DEPARTMENT_NAME en 失败!');
  END;
  --增加部门名称信息表
  --SELECT HR_DEPARTMENT_NAME_SEQ.NEXTVAL INTO INDEXDEPTNO FROM DUAL;
  BEGIN
    INSERT INTO HR_DEPARTMENT_NAME
      (SEQ,
       DEPTNO,
       LANGUAGE,
       CONTENT,
       CREATE_DATE,
       CREATED_BY,
       ACTIVITY,
       ORDERNO)
       SELECT HR_DEPARTMENT_NAME_SEQ.NEXTVAL,
              DEPTNO,
             'zh',
             NVL(ORG_NAME_LOCAL,ORG_NAME_ENG),
             SYSDATE,
             'SYSTEM',
             1,
             ORDERNO
         FROM (
      SELECT DEPTNO,
             ORG_NAME_LOCAL,
             ORG_NAME_ENG,
             ORDERNO,
             ROW_NUMBER() OVER(PARTITION BY DEPTNO ORDER BY D.CREATE_DATE DESC) CN
        FROM HR_DEPARTMENT D
       WHERE D.DEPTNO NOT IN (SELECT DEPTNO
                                FROM HR_DEPARTMENT_NAME HD
                               WHERE HD.LANGUAGE = 'zh') ) XX
            WHERE XX.CN = 1;

  EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        OUT_STR := '操作失败';
				DBMS_OUTPUT.PUT_LINE('INSERT HR_DEPARTMENT_NAME zh 失败!');
  END;

  --增加部门名称信息表
  BEGIN
    INSERT INTO HR_DEPARTMENT_NAME
      (SEQ,
       DEPTNO,
       LANGUAGE,
       CONTENT,
       CREATE_DATE,
       CREATED_BY,
       ACTIVITY,
       ORDERNO)
       SELECT HR_DEPARTMENT_NAME_SEQ.NEXTVAL,
              DEPTNO,
             'en',
             NVL(ORG_NAME_ENG,'*'),
             SYSDATE,
             'SYSTEM',
             1,
             ORDERNO
         FROM (
      SELECT DEPTNO,
             ORG_NAME_ENG,
             ORDERNO,
             ROW_NUMBER() OVER(PARTITION BY DEPTNO ORDER BY D.CREATE_DATE DESC) CN
        FROM HR_DEPARTMENT D
       WHERE D.DEPTNO NOT IN (SELECT DEPTNO
                                FROM HR_DEPARTMENT_NAME HD
                               WHERE HD.LANGUAGE = 'en') ) XX
            WHERE XX.CN = 1;
       EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        OUT_STR := '操作失败';
				DBMS_OUTPUT.PUT_LINE('INSERT HR_DEPARTMENT_NAME en 失败!');
     END;

    /*将已经传送的数据修改状态*/

      BEGIN
       UPDATE XGINF_ORGANIZATION_IF
        SET    TRANSFER_FLAG = 'Y',
               TRANSFER_DATE = SYSDATE
       WHERE   TRANSFER_FLAG = '0';
       COMMIT;
    END;



END SY_SYNC_ORGANIZATION_INFO;
/

