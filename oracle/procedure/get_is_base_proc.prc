CREATE OR REPLACE PROCEDURE "GET_IS_BASE_PROC" (IN_PAMONTH VARCHAR2,
                                               IN_CPNY_ID VARCHAR2)
-----------LGE 工资输入项目读取,插入到正式表中 proc
AUTHID CURRENT_USER IS
  VAR_MAP_CODE VARCHAR2(300) := '0';
  VAR_NO       VARCHAR2(300) := '0';

  NO_PERMIT EXCEPTION;

  CURSOR CUR_IS_BASE IS
    SELECT T.EMPNO,
         --  SUBSTR(T.REMK, INSTR(T.REMK, '|', -1, 1) + 1, 5) RETURNVALUE,
          SUBSTR(T.REMK, INSTR(T.REMK, '|', -1, 1) + 1, ( INSTR(T.REMK,'  ') -1) - (INSTR(T.REMK, '|', -1, 1))  ) RETURNVALUE,
     --  SUBSTR(T.REMK, INSTR(T.REMK, '|', -1, 3) + 1, INSTR(T.REMK, '|', -1, 2) -INSTR(T.REMK, '|', -1, 3) -1) RETURNVALUE,
           T.PAY_CD,
           T.PAYMNT_MON,
           T.PAY_CD_DESC
      FROM DATA_CHECK_PAY_HIST T, HR_EMPLOYEE HRE
     WHERE T.SUBSD_CD = IN_CPNY_ID
       AND T.EMPNO = HRE.EMPID
     ---  AND T.EMPNO='QA001231'
       AND T.PAYMNT_MON = IN_PAMONTH
       AND T.PAY_CD IN ('DF01', 'DF02', 'DF03', 'DF04', 'DF05', 'DF06',
            'DF20', 'DF21', 'DF22', 'DF23','DF25')
     ORDER BY T.PAY_CD;

BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';

  FOR IDBASE_ROW IN CUR_IS_BASE LOOP
    BEGIN
      --先删除数据

      DELETE IS_PARAM_DATA T
       WHERE T.PARAM_NO = /*  DECODE(IDBASE_ROW.PAY_CD,
                                 'DF01',--养老保险(公司)
                                 '349',
                                 'DF02',--公积金(公司)
                                 '360',
                                 'DF03',--失业保险(公司)
                                 '355',
                                 'DF04',--医疗保险(公司)
                                 '353',
                                 'DF05',--生育保险(公司)
                                 '357',
                                 'DF06',--工伤保险(公司)
                                 '358',
                                 'DF20',--养老保险(个人)
                                 '348',
                                 'DF21',--公积金(个人)
                                 '359',
                                 'DF22',--失业保险(个人)
                                 '354',
                                 'DF23',--医疗保险(个人)
                                 '352')
                           DECODE(IDBASE_ROW.PAY_CD,--QA
                                 'DF01',--养老保险(公司)
                                 '486',
                                 'DF02',--公积金(公司)
                                 '492',
                                 'DF03',--失业保险(公司)
                                 '482',
                                 'DF04',--医疗保险(公司)
                                 '488',
                                 'DF05',--生育保险(公司)
                                 '490',
                                 'DF06',--工伤保险(公司)
                                 '489',
                                 'DF20',--养老保险(个人)
                                 '485',
                                 'DF21',--公积金(个人)
                                 '491',
                                 'DF22',--失业保险(个人)
                                 '481',
                                 'DF23',--医疗保险(个人)
                                 '487')
                                DECODE(IDBASE_ROW.PAY_CD,--TA
                                 'DF01',--养老保险(公司)
                                 '370',
                                 'DF02',--公积金(公司)
                                 '378',
                                 'DF03',--失业保险(公司)
                                 '374',
                                 'DF04',--医疗保险(公司)
                                 '372',
                                 'DF05',--生育保险(公司)
                                 '376',
                                 'DF06',--工伤保险(公司)
                                 '375',
                                 'DF20',--养老保险(个人)
                                 '369',
                                 'DF21',--公积金(个人)
                                 '377',
                                 'DF22',--失业保险(个人)
                                 '373',
                                 'DF23',--医疗保险(个人)
                                 '371')
                                  DECODE(IDBASE_ROW.PAY_CD,--QD
                                 'DF01',--养老保险(公司)
                                 '415',
                                 'DF02',--公积金(公司)
                                 '418',
                                 'DF03',--失业保险(公司)
                                 '416',
                                 'DF04',--医疗保险(公司)
                                 '417',
                                 'DF05',--生育保险(公司)
                                 '419',
                                 'DF06',--工伤保险(公司)
                                 '420',
                                 'DF20',--养老保险(个人)
                                 '384',
                                 'DF21',--公积金(个人)
                                 '414',
                                 'DF22',--失业保险(个人)
                                 '386',
                                 'DF23',--医疗保险(个人)
                                 '385')
                                  DECODE(IDBASE_ROW.PAY_CD,--PN
                                 'DF01',--养老保险(公司)
                                 '472',
                                 'DF02',--公积金(公司)
                                 '478',
                                 'DF03',--失业保险(公司)
                                 '468',
                                 'DF04',--医疗保险(公司)
                                 '474',
                                 'DF05',--生育保险(公司)
                                 '476',
                                 'DF06',--工伤保险(公司)
                                 '475',
                                 'DF20',--养老保险(个人)
                                 '471',
                                 'DF21',--公积金(个人)
                                 '477',
                                 'DF22',--失业保险(个人)
                                 '467',
                                 'DF23',--医疗保险(个人)
                                 '473')
                                  DECODE(IDBASE_ROW.PAY_CD,
                                 'DF01',--养老保险(公司)--KS
                                 '444',
                                 'DF02',--公积金(公司)
                                 '450',
                                 'DF03',--失业保险(公司)
                                 '440',
                                 'DF04',--医疗保险(公司)
                                 '446',
                                 'DF05',--生育保险(公司)
                                 '448',
                                 'DF06',--工伤保险(公司)
                                 '447',
                                 'DF20',--养老保险(个人)
                                 '443',
                                 'DF21',--公积金(个人)
                                 '449',
                                 'DF22',--失业保险(个人)
                                 '439',
                                 'DF23',--医疗保险(个人)
                                 '445',
                                 'DF25',
                                 '504')
                                 DECODE(IDBASE_ROW.PAY_CD,
                                 'DF01',--养老保险(公司)--TR
                                 '573',
                                 'DF02',--公积金(公司)
                                 '574',
                                 'DF03',--失业保险(公司)
                                 '575',
                                 'DF04',--医疗保险(公司)
                                 '576',
                                 'DF05',--生育保险(公司)
                                 '578',
                                 'DF06',--工伤保险(公司)
                                 '577',
                                 'DF20',--养老保险(个人)
                                 '555',
                                 'DF21',--公积金(个人)
                                 '556',
                                 'DF22',--失业保险(个人)
                                 '557',
                                 'DF23',--医疗保险(个人)
                                 '558',
                                 'DF25',--保险补扣个人
                                 '580')*/
                                 DECODE(IDBASE_ROW.PAY_CD,
                                 'DF01',--养老保险(公司)--ND
                                 '458',
                                 'DF02',--公积金(公司)
                                 '464',
                                 'DF03',--失业保险(公司)
                                 '454',
                                 'DF04',--医疗保险(公司)
                                 '460',
                                 'DF05',--生育保险(公司)
                                 '462',
                                 'DF06',--工伤保险(公司)
                                 '461',
                                 'DF20',--养老保险(个人)
                                 '457',
                                 'DF21',--公积金(个人)
                                 '463',
                                 'DF22',--失业保险(个人)
                                 '453',
                                 'DF23',--医疗保险(个人)
                                 '459',
                                 'DF25',--保险补扣个人
                                 '505')
         AND T.PERSON_ID = get_emp_personid(IDBASE_ROW.EMPNO, IN_CPNY_ID)
         AND TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -0),
                     'YYYYMM') BETWEEN T.START_MONTH AND
             NVL(T.END_MONTH, '204912');
      --再插入数据
      INSERT INTO IS_PARAM_DATA
        (PARAM_DATA_NO,
         PARAM_NO,
         PERSON_ID,
         RETURN_VALUE,
         CPNY_ID,
         START_MONTH,
         END_MONTH,
         CREATE_DATE,
         CREATED_BY,
         REMARK,
         ACTIVITY)
         VALUES
        (
        IS_PARAM_DATA_SEQ.NEXTVAL,

              DECODE(IDBASE_ROW.PAY_CD,
                                 'DF01',--养老保险(公司)--ND
                                 '458',
                                 'DF02',--公积金(公司)
                                 '464',
                                 'DF03',--失业保险(公司)
                                 '454',
                                 'DF04',--医疗保险(公司)
                                 '460',
                                 'DF05',--生育保险(公司)
                                 '462',
                                 'DF06',--工伤保险(公司)
                                 '461',
                                 'DF20',--养老保险(个人)
                                 '457',
                                 'DF21',--公积金(个人)
                                 '463',
                                 'DF22',--失业保险(个人)
                                 '453',
                                 'DF23',--医疗保险(个人)
                                 '459',
                                 'DF25',--保险补扣个人
                                 '505'),
         get_emp_personid(IDBASE_ROW.EMPNO, IN_CPNY_ID),
         IDBASE_ROW.RETURNVALUE,
         IN_CPNY_ID,
         IDBASE_ROW.PAYMNT_MON,
         IDBASE_ROW.PAYMNT_MON,
         SYSDATE,
         'SYS',
         IDBASE_ROW.PAY_CD_DESC,
         1);
    END;
  END LOOP;

  COMMIT;
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

