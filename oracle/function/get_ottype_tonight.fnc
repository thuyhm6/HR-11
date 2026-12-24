CREATE OR REPLACE FUNCTION "GET_OTTYPE_TONIGHT" (V_FROM_TIME    VARCHAR2, --  申請開始時間
                                              IN_AR_DATE_STR VARCHAR2, --APPLY_OT_DATE
                                              IN_PERSON_ID   VARCHAR2, --
                                              IN_KUADAY      VARCHAR2,--是否跨天
                                              IN_TYPE_CODE    VARCHAR2,--加班类型
                                              IN_TESHU_YN     VARCHAR2,
                                              VAR_CPNY_ID    VARCHAR2,
                                              IN_FLAG         VARCHAR2)
  RETURN VARCHAR2 IS

  V_OT_TYPE VARCHAR2(20);


  VAR_SHIFTNO          AR_SHIFT010.SHIFT_NO%TYPE; --员工当日班次号
  VAR_PREVIOUS_SHIFTNO AR_SHIFT010.SHIFT_NO%TYPE; --员工前日班次号


  VAR_SHIFTFROMTIME          DATE; --当天应工作开始时间
  VAR_SHIFTTOTIME            DATE; --当天应工作结束时间
  VAR_PERVIOUS_SHIFTFROMTIME DATE; --前日班次开始时间
  VAR_PREVIOUS_SHIFTTOTIME   DATE; --前日班次结束时间
  VAR_NEXT_SHIFTFROMTIME     DATE; --次日班次开始时间
  V_RETURN_DATE              VARCHAR2(20);
  VAR_IF_YEBAN               VARCHAR2(20);
  VAR_DATATYPE               VARCHAR2(20);
  VAR_FINAL_CODE             VARCHAR2(20);
  V_TIAOXIU_FLAG             NUMBER;
  VAR_ADJUST_YN               VARCHAR2(20);

BEGIN

  V_OT_TYPE := IN_TYPE_CODE;
  VAR_SHIFTNO := GET_AR_SHIFTNO(IN_PERSON_ID, IN_AR_DATE_STR, VAR_CPNY_ID);
  VAR_PREVIOUS_SHIFTNO := GET_AR_SHIFTNO(IN_PERSON_ID,
                                         TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY-MM-DD') - 1,'YYYY/MM/DD'),
                                         VAR_CPNY_ID);

   SELECT COUNT(CODE_NO) INTO V_TIAOXIU_FLAG FROM SY_CODE C WHERE get_wq_name(CODE_NO) LIKE '%休%'
                   and c.parent_code_no='31'
                   AND C.CODE_NO = IN_TYPE_CODE;

                   /* IF 1=1 THEN



                     	V_OT_TYPE :=  IN_TYPE_CODE;
                  		V_RETURN_DATE :=  IN_AR_DATE_STR;
                         IF IN_FLAG = 'A' THEN
                             RETURN V_OT_TYPE;
                          ELSE
                             RETURN V_RETURN_DATE;
                          END IF;
                    END IF;  */




    IF IN_KUADAY<>1 AND VAR_CPNY_ID <> 'LGECH' THEN
            BEGIN
                    SELECT COUNT(*) INTO VAR_IF_YEBAN FROM  AR_SHIFT010  A,AR_SHIFT020 B WHERE A.SHIFT_NO=B.SHIFT_NO
            AND A.CPNY_ID=VAR_CPNY_ID AND get_global_name(A.SHIFT_NO,'zh') LIKE '%夜%'
            and
            A.SHIFT_NO=VAR_PREVIOUS_SHIFTNO   ;
            EXCEPTION
                     WHEN NO_DATA_FOUND THEN
                     VAR_IF_YEBAN := 0;

           END;
           IF VAR_IF_YEBAN >0 THEN
                           --前日班次類型
                    VAR_DATATYPE :=    GET_AR_DATETYPE(IN_PERSON_ID, TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')-1,'YYYY/MM/DD'), VAR_CPNY_ID);


                     SELECT MIN(BEGIN_DAY_OFFSET -- 对于“常白班”等班次可能存在多条班次信息
                       + TO_DATE(IN_AR_DATE_STR || ' ' ||
                                 TO_CHAR(FROM_TIME, 'HH24:mi:ss'),
                                 'YYYY/MM/DD HH24:mi:ss')),
                   MAX(END_DAY_OFFSET +
                       TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(TO_TIME, 'HH24:mi:ss'),
                               'YYYY/MM/DD HH24:mi:ss'))
                  INTO VAR_SHIFTFROMTIME, VAR_SHIFTTOTIME
                     FROM AR_SHIFT020 A2, AR_SHIFT010 A1
                    WHERE A2.SHIFT_NO = A1.SHIFT_NO
                    AND A2.SHIFT_NO = VAR_SHIFTNO;




                      BEGIN
                        /*取出前日班次标准开始、结束时间*/
                        SELECT MIN(BEGIN_DAY_OFFSET +
                                   TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(FROM_TIME, 'HH24:mi:ss'), 'YYYY/MM/DD HH24:mi:ss') - 1),
                               MAX(END_DAY_OFFSET +
                                   TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(TO_TIME, 'HH24:mi:ss'),'YYYY/MM/DD HH24:mi:ss') - 1)
                          INTO VAR_PERVIOUS_SHIFTFROMTIME, VAR_PREVIOUS_SHIFTTOTIME
                          FROM AR_SHIFT020
                         WHERE SHIFT_NO = VAR_PREVIOUS_SHIFTNO;
                       ---  DBMS_OUTPUT.PUT_LINE('---------VAR_SHIFTNO-----------: ' || VAR_PERVIOUS_SHIFTFROMTIME || VAR_PREVIOUS_SHIFTTOTIME );
                      EXCEPTION
                        WHEN NO_DATA_FOUND THEN
                          VAR_PREVIOUS_SHIFTTOTIME := TO_DATE(IN_AR_DATE_STR || ' 00:00:00','YYYY/MM/DD HH24:MI:SS') - 1;
                      END;

            END IF;




          IF  VAR_IF_YEBAN >0 AND VAR_DATATYPE='1440' THEN


          	IF  IN_TESHU_YN='1' AND   TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS') > VAR_PERVIOUS_SHIFTFROMTIME AND TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS') < VAR_PREVIOUS_SHIFTTOTIME AND
            TO_DATE(TO_CHAR(VAR_PERVIOUS_SHIFTFROMTIME,'YYYY/MM/DD'),'YYYY/MM/DD') = TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')   THEN -- 前日班次内 AND 开始日期 =班次开始日期

          	         	V_OT_TYPE  :=   '218181'; --特殊平时加班(付薪)
          	        	V_RETURN_DATE :=   IN_AR_DATE_STR;
            ELSIF IN_TESHU_YN='1' AND     TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS') > VAR_PERVIOUS_SHIFTFROMTIME AND TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS') < VAR_PREVIOUS_SHIFTTOTIME AND
                 TO_DATE(TO_CHAR(VAR_PERVIOUS_SHIFTFROMTIME,'YYYY/MM/DD'),'YYYY/MM/DD') < TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')  THEN --前日班次内 AND 开始日期 > 班次开始日期

          		      V_OT_TYPE  :=   '218181'; --特殊平时加班(付薪)
          	     	  V_RETURN_DATE:=   TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')-1,'YYYY/MM/DD');
            ELSIF IN_TESHU_YN = '1' AND TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS')>= VAR_PREVIOUS_SHIFTTOTIME AND  TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS')<=VAR_SHIFTFROMTIME THEN
                         ---如果加班开始时间=当日班次开始时间，说明已经是今天的加班
                              IF TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS') =VAR_SHIFTFROMTIME  THEN
                                          V_OT_TYPE := IN_TYPE_CODE;
          	                             	V_RETURN_DATE :=  IN_AR_DATE_STR;
                              ELSE
                                          V_OT_TYPE  :=   '218181'; --特殊平时加班(付薪)
                                          V_RETURN_DATE :=   IN_AR_DATE_STR;

                              END IF;


          	ELSIF IN_TESHU_YN <>'1' AND TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS')>= VAR_PREVIOUS_SHIFTTOTIME AND  TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS')<=VAR_SHIFTFROMTIME THEN

                              IF TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS') =VAR_SHIFTFROMTIME  THEN
                                          V_OT_TYPE := IN_TYPE_CODE;
          	                             	V_RETURN_DATE :=  IN_AR_DATE_STR;
                              ELSE

                                       	V_OT_TYPE :=   '32';--平时加班(付薪)
                    	                   V_RETURN_DATE := TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')-1,'YYYY/MM/DD');
                              END IF;

          	ELSE
          	        V_OT_TYPE := IN_TYPE_CODE;
          	      	V_RETURN_DATE :=  IN_AR_DATE_STR;

          	END IF;

          ELSIF   VAR_IF_YEBAN >0 AND VAR_DATATYPE='1441' THEN


          	IF IN_TESHU_YN=1 AND   TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS') > VAR_PERVIOUS_SHIFTFROMTIME AND TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS') < VAR_PREVIOUS_SHIFTTOTIME AND
            TO_DATE(TO_CHAR(VAR_PERVIOUS_SHIFTFROMTIME,'YYYY/MM/DD'),'YYYY/MM/DD') = TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')     THEN

          		V_OT_TYPE     :=    '277592';  --  特殊周末加班;
          		V_RETURN_DATE :=  IN_AR_DATE_STR;
            ELSIF IN_TESHU_YN=1 AND    TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS') > VAR_PERVIOUS_SHIFTFROMTIME AND TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS') < VAR_PREVIOUS_SHIFTTOTIME AND
            TO_DATE(TO_CHAR(VAR_PERVIOUS_SHIFTFROMTIME,'YYYY/MM/DD'),'YYYY/MM/DD') < TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')     THEN

          		V_OT_TYPE         :=   '277592';--  特殊周末加班;
          		V_RETURN_DATE    :=    TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')-1,'YYYY/MM/DD');
           ELSIF IN_TESHU_YN = 1  AND TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS')>= VAR_PREVIOUS_SHIFTTOTIME AND (TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS')- 1/(24*60))< VAR_SHIFTTOTIME THEN
             	V_OT_TYPE         :=   '277592';--  特殊周末加班;
            	V_RETURN_DATE :=  IN_AR_DATE_STR;
          	ELSIF IN_TESHU_YN <>1  AND TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS')>= VAR_PREVIOUS_SHIFTTOTIME AND  (TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS')- 1/(24*60))< VAR_SHIFTTOTIME THEN
          		V_OT_TYPE :=    '217871';  --周末夜班加班（付薪）
          		V_RETURN_DATE := TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')-1,'YYYY/MM/DD');
          	ELSE
          		V_OT_TYPE :=  '217871';  --周末夜班加班（付薪）
          		V_RETURN_DATE :=  IN_AR_DATE_STR;

          	END IF;
          ELSIF    VAR_IF_YEBAN >0 AND  VAR_DATATYPE='1442'  THEN




                  	 IF   IN_TESHU_YN <>1  AND TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS')> VAR_PREVIOUS_SHIFTTOTIME AND  TO_DATE(V_FROM_TIME,'YYYY/MM/DD HH24:MI:SS')<VAR_SHIFTFROMTIME THEN
                  		V_OT_TYPE :=     '217872'; --法定假夜班加班(付薪)
                  		V_RETURN_DATE :=  TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD')-1,'YYYY/MM/DD');
                      ELSE
                  		V_OT_TYPE :=  '217872';
                  		V_RETURN_DATE :=  IN_AR_DATE_STR;

                     END IF;



           ELSE

             SELECT DISTINCT SS.OT_TYPE_CODE INTO VAR_FINAL_CODE
			                   FROM ESS_OT_CODE_MAPPING SS
		                             	 WHERE 1=1

			       AND   SS.APPLY_TYPE_CODE = nvl(IN_TYPE_CODE,0)
			          AND SS.ADJUST_YN = nvl(VAR_ADJUST_YN,0)
			         AND SS.OT_PLACE_TYPE = nvl(VAR_ADJUST_YN,'INSIDE')
               AND SS.TESHU_YN=NVL(IN_TESHU_YN,0)
               AND ROWNUM=1;


                    SELECT COUNT(CODE_NO) INTO V_TIAOXIU_FLAG FROM SY_CODE C WHERE get_wq_name(CODE_NO) LIKE '%休%'
                   and c.parent_code_no='31'
                   AND C.CODE_NO = IN_TYPE_CODE;

                    IF V_TIAOXIU_FLAG = 0 THEN

                     IF VAR_FINAL_CODE IS NULL OR VAR_FINAL_CODE = '' THEN

                     VAR_FINAL_CODE := '32';
                     END IF;


                     	V_OT_TYPE :=  IN_TYPE_CODE;
                  		V_RETURN_DATE :=  IN_AR_DATE_STR;
                    ELSE

                     	V_OT_TYPE :=  IN_TYPE_CODE;
                  		V_RETURN_DATE :=  IN_AR_DATE_STR;
                    END IF;



          END IF;

    ELSIF IN_KUADAY=1 AND  VAR_CPNY_ID <> 'LGECH'   THEN

            BEGIN
                    SELECT COUNT(*) INTO VAR_IF_YEBAN FROM  AR_SHIFT010  A,AR_SHIFT020 B WHERE A.SHIFT_NO=B.SHIFT_NO
                     AND A.CPNY_ID=VAR_CPNY_ID AND get_global_name(A.SHIFT_NO,'zh') LIKE '%夜%' and
                   A.SHIFT_NO=VAR_SHIFTNO;
            EXCEPTION
                     WHEN NO_DATA_FOUND THEN
                     VAR_IF_YEBAN := 0;

            END;
           IF VAR_IF_YEBAN >0 THEN
                           -- 班次類型
                    VAR_DATATYPE :=    GET_AR_DATETYPE(IN_PERSON_ID, IN_AR_DATE_STR, VAR_CPNY_ID);

                    IF VAR_DATATYPE = '1440' THEN
                       V_OT_TYPE    :=  IN_TYPE_CODE;
                    ELSIF VAR_DATATYPE  = '1441' THEN
                    	V_OT_TYPE :=    '217871';  --周末夜班加班（付薪）
                    ELSIF VAR_DATATYPE = '1442' THEN
                    V_OT_TYPE :=     '217872'; --法定假夜班加班(付薪)
                    END IF;

		                V_RETURN_DATE :=  IN_AR_DATE_STR;


           ELSE

	        	V_OT_TYPE :=  IN_TYPE_CODE;
		        V_RETURN_DATE :=  IN_AR_DATE_STR;

           END IF;


    END IF;
    IF  VAR_CPNY_ID = 'LGECH' THEN
        	V_OT_TYPE :=  IN_TYPE_CODE;
		     V_RETURN_DATE :=  IN_AR_DATE_STR;
    END IF;

    IF IN_FLAG = 'A' THEN
       RETURN V_OT_TYPE;
    ELSE
       RETURN V_RETURN_DATE;
    END IF;




END;
/

