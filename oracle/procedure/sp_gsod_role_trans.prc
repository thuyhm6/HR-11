CREATE OR REPLACE PROCEDURE "SP_GSOD_ROLE_TRANS" (V_SUBSD_CD   IN VARCHAR2,
                                               V_EMPNO      IN VARCHAR2,
                                               V_ROLE_INFO  IN SP_GSOD_ROLE_TBL,
                                               V_UPDT_USER  IN VARCHAR2,
                                               P_ERROR_CODE OUT NUMBER,
                                               P_ERROR_MSG  OUT VARCHAR2) IS
/******************************************************************************
       REVISIONS:
       Ver        Date            Author               Description
       ---------  ----------  ---------------  ------------------------------------
        1.0        2014-7-2     Wang Qiang       从GSOD   进行权限申请
  ***********************************************************************************/
  E_ERR EXCEPTION;
  V_USER_NO   VARCHAR2(20);
  V_GROU_NO   VARCHAR2(20);
BEGIN




     select u.user_no
       into V_USER_NO
       from hr_employee e, sy_user u
      where e.person_id = u.person_id
        AND E.EMPID = V_EMPNO
        AND E.CPNY_ID = V_SUBSD_CD;



  BEGIN
    --      先删除之前的权限

    FOR J IN 1 .. V_ROLE_INFO.COUNT
    LOOP
--根据工号 法人 角色id删除原来的权限

          DELETE FROM SY_USER_RELATION SUR
           WHERE SUR.USER_NO IN
                 (SELECT USER_NO
                    FROM SY_USER SU, HR_EMPLOYEE C
                   WHERE C.PERSON_ID = SU.PERSON_ID
                     AND C.EMPID = V_EMPNO
                     AND C.CPNY_ID = V_SUBSD_CD
                     AND SUR.ROLE_GROUP_NO =
                         (SELECT GSO.SY_ROLE_GROUP_NO
                            FROM SY_ROLE_GROUP_GSOD GSO
                           WHERE GSO.GROUPNO = V_ROLE_INFO(J).ROLE_ID
                             AND GSO.CPNY_ID = V_SUBSD_CD));

    END LOOP;

    FOR I IN 1 .. V_ROLE_INFO.COUNT
    LOOP
    --根据法人和 gsod的code找到 相应的角色
    SELECT GSO.SY_ROLE_GROUP_NO
      INTO V_GROU_NO
      FROM SY_ROLE_GROUP_GSOD GSO
     WHERE GSO.Groupno = V_ROLE_INFO(I).ROLE_ID
       AND GSO.CPNY_ID = V_SUBSD_CD;


      --  后创建选择的新权限，把上面获取的角色赋予申请的员工
      INSERT INTO SY_USER_RELATION
        (
         USER_NO,
         role_group_no,
         create_date,
         update_date,
         updated_by,
         activity)
      VALUES
        (V_USER_NO,
         V_GROU_NO,
         SYSDATE,
         SYSDATE,
         V_UPDT_USER,
         1);

    END LOOP;

    P_ERROR_CODE := 1;
    P_ERROR_MSG  := '[SP_GSOD_ROLE_TRANS] Success:';

    COMMIT;

  EXCEPTION
    WHEN E_ERR THEN
      P_ERROR_CODE := 0;
      P_ERROR_MSG  := '[SP_GSOD_ROLE_TRANS] Error:' || SQLERRM;
      ROLLBACK;
    WHEN OTHERS THEN
      /*Start: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
      SYS_PROCESS_ERROR('LGE',
                        'SP_GSOD_ROLE_TRANS',
                        'SY_USER_RELATION',
                        'INSERT',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);
      /*End: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
      P_ERROR_CODE := 0;
      P_ERROR_MSG  := '[SP_GSOD_ROLE_TRANS] Error:' || SQLERRM;
      ROLLBACK;
  END;

END SP_GSOD_ROLE_TRANS;
/

