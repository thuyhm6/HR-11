CREATE OR REPLACE PROCEDURE "CONV_FROM_CHRS10" IS



BEGIN

  BEGIN

   DELETE FROM CONV_EMPLOYEE WHERE YYYYMMDD = TO_CHAR(SYSDATE-1,'YYYYMMDD');

   INSERT INTO CONV_EMPLOYEE
     (YYYYMMDD,
      CPNY_ID,
      EMPID,
      LOCAL_NAME,
      LOVE_FUND_PAYMENT_TYPE,
      IF_PAYMENT_RENT,
      IF_PAYMENT_MEDICAL,
      IF_PAYMENT_EDUCATION,
      EMP_TYPE_CODE,
      EMP_TYPE_START_DATE,
      INSRAREA_ID,
      INSRAREA_ID_INS,
      YY_VAC_STD_DATE,
      PROD_TP,
      PROMTR_TP,
      STAR_TP,
      PART_TIME_YN,
      COMM_YN,
      EVS_TYPE_CODE,
      DATE_LEFT,
      SYSTEM_FLAG,
      STATUS,
      DEPTNO,
      ID_CARD_NO,
      BANK_NAME,
      CARD_NO,
      ANSAL,
      BASE_PAY,
      EXPNS_BANK_ACCT_NO,
      EXPNS_BANK_BRNCH_NM,
      PAY_GRADE,
      PAY_STEP,
      PAYMNT_TERM,
      VARB_PAY,
      PROB_START_DATE,
      PROB_END_DATE,
      PROB_RATIO,
      SHIFT_NO,
      DOB,
      EMAIL,
      OFFICE_PHONE,
      HOME_PHONE,
      SEXCODE,
      IDCARD_NO,
      CELLPHONE,
      NATIONALITY_CODE,
      FINAL_DEGREE_CODE,
      FINAL_SCHOOL,
			SALARY_CALC_FLAG,
			POSITION_NO     ,
      DUTY_NO         ,
      DATE_STARTED    ,
      EMP_TP          ,
      FSE_YN          ,
      JOB_FAM         ,
      JOB_GR         ,
      JOB_TITLE_CD,
			DATE_STARTED_LGE )
     SELECT TO_CHAR(SYSDATE - 1, 'yyyymmdd') YYYYMMDD,
            A.SUBSD_CD CPNY_ID,
            A.EMPNO EMPID,
            A.CN_NM LOCAL_NAME,
            (SELECT DECODE(DON_TP, 'T', '小数点取整', '定额')
               FROM PAY_EMP_DON_AMT@DL_CHRSPROD
              WHERE SUBSD_CD = A.SUBSD_CD
                AND EMPNO = A.EMPNO
                AND USE_YN = 'Y'
                AND ROWNUM = 1) LOVE_FUND_PAYMENT_TYPE,
            (SELECT DECODE(HOUSE_PAY_FLAG, 'E', '个人', 'C', '公司')
               FROM PAY_EMP_FSE_EXPAND@DL_CHRSPROD
              WHERE SUBSD_CD = A.SUBSD_CD
                AND EMPNO = A.EMPNO) IF_PAYMENT_RENT,
            NVL((SELECT 'Y'
                  FROM PAY_INSR_BY_EMP@DL_CHRSPROD
                 WHERE SUBSD_CD = A.SUBSD_CD
                   AND EMPNO = A.EMPNO
                   AND GR_CD = 'PC005'
                   AND PAY_CD = 'DF23'), 'N') IF_PAYMENT_MEDICAL,
            NVL((SELECT 'Y'
                  FROM PAY_INDIV_APP_PAY@DL_CHRSPROD
                 WHERE SUBSD_CD = A.SUBSD_CD
                   AND EMPNO = A.EMPNO
                   AND PAY_CD = 'AD26'
                   AND GR_CD = 'PC005'
                   AND USE_YN = 'Y'
                   AND ('201406' BETWEEN APP_MON AND EXPIR_MON OR
                       '201407' BETWEEN APP_MON AND EXPIR_MON OR
                       '201408' BETWEEN APP_MON AND EXPIR_MON)
                   AND ROWNUM = 1), 'N') IF_PAYMENT_EDUCATION,
            (SELECT CN_CD_NM
               FROM SYS_COM_CD@DL_CHRSPROD
              WHERE GR_CD = 'SC005'
                AND CD = B.JOB_TP) EMP_TYPE_CODE,
            (SELECT MIN(TO_DATE(STRT_DATE,'YYYYMMDD'))
               FROM SYS_JOB_TP_HIST@DL_CHRSPROD T
              WHERE SUBSD_CD = A.SUBSD_CD
                AND EMPNO = A.EMPNO
                AND JOB_TP = B.JOB_TP
                AND RGST_DTIME = (SELECT MAX(RGST_DTIME)
                                    FROM SYS_JOB_TP_HIST@DL_CHRSPROD
                                   WHERE SUBSD_CD = A.SUBSD_CD
                                     AND EMPNO = A.EMPNO
                                     AND JOB_TP = B.JOB_TP)) EMP_TYPE_START_DATE,
            (SELECT CN_INSRAREA_NM
               FROM PAY_INSRAREA@DL_CHRSPROD
              WHERE INSRAREA_ID = B.INSRAREA_ID) INSRAREA_ID,
            (SELECT CN_INSRAREA_NM
               FROM PAY_INSRAREA@DL_CHRSPROD
              WHERE INSRAREA_ID = B.FUND_INSRAREA_ID) INSURANCE_COMPANY,
            TO_DATE(DECODE(CONV_ISDATE(B.YY_VAC_STD_DATE), 1,B.YY_VAC_STD_DATE, NULL), 'yyyymmdd') YY_VAC_STD_DATE,
            E.PROD_TP PROD_TP,
						DECODE(A.SUBSD_CD,'LGECH',
															DECODE(C.LABOR_UNION_JOIN_YN, 'Y', 'LG现场督导',
																		 (SELECT CN_CD_NM
																				 FROM SYS_COM_CD@DL_CHRSPROD
																				WHERE GR_CD = 'PC023'
																					AND CD = C.PROMTR_TP)),NULL) PROMTR_TP,
            C.STAR_TP STAR_TP,
            C.PART_TIME_YN PART_TIME_YN,
            C.COMM_YN COMM_YN,
            (SELECT CN_CD_NM
               FROM SYS_COM_CD@DL_CHRSPROD
              WHERE GR_CD = 'SC005'
                AND CD = B.JOB_TP
                AND CD LIKE 'R3%') EVS_TYPE_CODE,
            TO_DATE(DECODE(CONV_ISDATE(A.RETIR_DATE), 1, A.RETIR_DATE, NULL),'yyyymmdd') DATE_LEFT,
            (CASE
              WHEN SUBSTR(A.EMPNO, 1, 3) = 'T' || SUBSTR(A.SUBSD_CD, 4, 2) THEN
               'C'
              ELSE
               'G'
            END) SYSTEM_FLAG,
            A.TENU_STAT STATUS,
            A.ORG_ID DEPTNO,
            A.SSN ID_CARD_NO,
            A.BANK_BRNCH_NM BANK_NAME,
            A.BANK_ACCT_NO CARD_NO,
            A.ANSAL ANSAL,
            A.BASE_PAY BASE_PAY,
            A.EXPNS_BANK_ACCT_NO EXPNS_BANK_ACCT_NO,
            A.EXPNS_BANK_BRNCH_NM EXPNS_BANK_BRNCH_NM,
            A.PAY_GRADE PAY_GRADE,
            A.PAY_STEP PAY_STEP,
            A.PAYMNT_TERM PAYMNT_TERM,
            A.VARB_PAY VARB_PAY,
						TO_DATE(DECODE(CONV_ISDATE(A.PROB_STRT_DATE), 1,A.PROB_STRT_DATE, NULL), 'yyyymmdd') PROB_START_DATE,
            TO_DATE(DECODE(CONV_ISDATE(A.PROB_END_DATE), 1,A.PROB_END_DATE, NULL), 'yyyymmdd') PROB_END_DATE,
            A.PROB_PAY_RAT PROB_RATIO,
            A.SHIFT_NO SHIFT_NO,
            TO_DATE(DECODE(CONV_ISDATE(A.BIRTH),1,A.BIRTH,NULL), 'yyyymmdd') DOB,
            A.EMAIL_ADDR EMAIL,
            F.OFFICE_TEL OFFICE_PHONE,
            F.HOME_TEL HOME_PHONE,
            A.GNDR SEXCODE,
            A.ID_CARD_NO IDCARD_NO,
            F.MOBILE_NUMBER CELLPHONE,
            A.NATION_CD NATIONALITY_CODE,
            F.SCLCARER_CD FINAL_DEGREE_CODE,
            F.SCHOOL_NM FINAL_SCHOOL,
						NVL((SELECT 'N'
									 FROM PAY_NO_PAYMNT_EMP@DL_CHRSPROD
									WHERE  SUBSD_CD = A.SUBSD_CD
										AND  PAYMNT_STOP_TP = 'P'
										AND  EMPNO = A.EMPNO
										AND  TO_CHAR(SYSDATE,'YYYYMM') BETWEEN STRT_MON AND END_MON
										AND  USE_YN = 'Y'
										AND ROWNUM = 1),'Y') ,
						A.JOB_POSI_CD ,
						A.JOB_DUTY_CD ,
						TO_DATE(DECODE(CONV_ISDATE(A.SUBSD_HIRE_DATE),1,A.SUBSD_HIRE_DATE,NULL), 'yyyymmdd'),
						A.EMP_TP          ,
						A.FSE_YN          ,
						A.JOB_FAM         ,
						A.JOB_GR         ,
						A.JOB_TITLE_CD,
						TO_DATE(DECODE(CONV_ISDATE(A.LGE_HIRE_DATE),1,A.LGE_HIRE_DATE,NULL), 'yyyymmdd')
       FROM INF_EMP@DL_CHRSPROD               A,
            SYS_EMP_ADIT_INFO@DL_CHRSPROD     B,
            EMP_MASTER@DL_CHRSPROD            C,
            INC_PROD_TP_BY_PROMTR@DL_CHRSPROD E,
            EMP_MASTER_LGE@DL_CHRSPROD        F
      WHERE A.SUBSD_CD = B.SUBSD_CD
        AND A.EMPNO = B.EMPNO
        AND A.SUBSD_CD = C.SUBSD_CD(+)
        AND A.EMPNO = C.EMPNO(+)
        AND A.SUBSD_CD = E.SUBSD_CD(+)
        AND A.EMPNO = E.EMPNO(+)
        AND A.SUBSD_CD = F.SUBSD_CD(+)
        AND A.EMPNO = F.EMPNO(+)
        --AND A.EMPNO NOT LIKE 'NT%'
        --AND A.EMPNO NOT LIKE 'TCH%'
				AND A.SUBSD_CD NOT IN ('LGECH','LGEND','LGEHZ','LGEHN','LGEKS','LGEPN','LGEQD','LGESY','LGEYT','LGETA','LGEQA')
        AND (A.TENU_STAT IN ('W','L') OR A.RETIR_DATE >= '20140101');



  EXCEPTION
    WHEN OTHERS THEN
      SYS_PROCESS_ERROR('LGE',
                        'CONV_FROM_CHRS10',
                        'CONV_EMPLOYEE',
                        'INSERT',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);
      ROLLBACK;
      DBMS_OUTPUT.PUT_LINE('CONV_EMPLOYEE: ' ||SQLCODE||': '|| SQLERRM);
  END;




	/* IF TO_CHAR(SYSDATE,'DD') >= '20' THEN

	    BEGIN

			 DELETE FROM CONV_INSURANCE WHERE YYYYMMDD = TO_CHAR(SYSDATE - 1, 'yyyymmdd');

			 INSERT INTO CONV_INSURANCE
				 (YYYYMMDD,
					CNPY_ID,
					PAY_AREA_CD,
					EMPID,
					PAY_CD,
					INSR_DESC,
					INSR_BASE_AMT)
				 SELECT DISTINCT
								TO_CHAR(SYSDATE - 1, 'yyyymmdd'),
								B.SUBSD_CD,
								A.PAY_AREA_CD,
								E.EMPNO,
								B.PAY_CD,
								C.CN_CD_NM,
								E.PTN_AMT
					 FROM PAY_INSR_PTN_BY_EMP@DL_CHRSPROD E,
								PAY_INSR_PTN_MASTER@DL_CHRSPROD A,
								PAY_INSR_PTN_DTL@DL_CHRSPROD    B,
								SYS_COM_CD@DL_CHRSPROD          C,
								INF_EMP@DL_CHRSPROD             P,
								PAY_ORG_PAY_AREA@DL_CHRSPROD    O,
								PAY_INSR_BY_EMP@DL_CHRSPROD     D
					WHERE E.SUBSD_CD = P.SUBSD_CD
						AND E.EMPNO = P.EMPNO
						AND P.SUBSD_CD = O.SUBSD_CD
						AND P.ORG_ID = O.ORG_ID
						AND E.PAY_AREA_CD = O.PAY_AREA_CD
						AND E.PAY_AREA_CD = A.PAY_AREA_CD
						AND E.PTN_ID = A.PTN_ID
						AND A.PAY_AREA_CD = B.PAY_AREA_CD
						AND A.PTN_ID = B.PTN_ID
						AND B.PAY_CD = C.CD
						AND E.EMPNO = D.EMPNO
						AND B.PAY_CD = D.PAY_CD
						AND E.USE_YN = 'Y'
						AND A.USE_YN = 'Y'
						AND B.USE_YN = 'Y'
						AND D.USE_YN = 'Y'
						AND C.GR_CD = 'PC005'
						--AND P.EMPNO NOT LIKE 'NT%'
						--AND P.EMPNO NOT LIKE 'TCH%'
						AND E.SUBSD_CD NOT IN ('LGENT','LGENP','LGESH')
						AND (P.TENU_STAT = 'W' OR P.RETIR_DATE >= '20140901');

			EXCEPTION
				WHEN OTHERS THEN
					SYS_PROCESS_ERROR('LGE',
														'CONV_FROM_CHRS10',
														'CONV_INSURANCE',
														'INSERT',
														SQLCODE,
														SUBSTR(SQLERRM, 1, 2000),
														NULL);
					ROLLBACK;
					DBMS_OUTPUT.PUT_LINE('CONV_INSURANCE: ' ||SQLCODE||': '|| SQLERRM);
			END;


		END IF;*/



  COMMIT;

END CONV_FROM_CHRS10;
/

