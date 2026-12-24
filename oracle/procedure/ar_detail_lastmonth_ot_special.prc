CREATE OR REPLACE PROCEDURE "AR_DETAIL_LASTMONTH_OT_SPECIAL" (IN_CPNY_ID VARCHAR2 ,IN_PERSON_ID   VARCHAR2,IN_AR_DATE_STR VARCHAR2,IN_INTIME DATE ,IN_OUTTIME DATE)
---明细存储加班特殊计算
AUTHID CURRENT_USER IS
  VAR_COUNT            INT; --记数
  VAR_GROUPNO          VARCHAR2(10); --员工组号,如未分组则值为'constant'
  VAR_INTIME           DATE;--实际打开进门时间
  VAR_OUTTIME          DATE ;--实际打开出门时间
  VAR_LOG_LEVEL INT := 0;
  VAR_TEMP_QUANTITY NUMBER; --考勤临时项目数值
  VAR_QUANTITY      NUMBER; --考勤项目数值
  VAR_OT_STARTTIME  DATE; --平时加班应开始加班
  VAR_APPLY_DEDUCT  NUMBER; --扣除时间（min）
  VAR_WORKSHIFTNO   VARCHAR2(20); --员工上班的班次
  VAR_D_COUNT   INT; --记数 (扣除计算用)
  VAR_D_TOTAL   NUMBER; --当天加班申请总时长
  VAR_D_QUANTITY   NUMBER; --考勤项目数值 (扣除计算用)
  VAR_REAL_DEDUCT   NUMBER; --打卡时长扣除时间 (扣除计算用)
  VAR_REAL_QUANTITY   NUMBER; --打卡时长 (扣除计算用)
  VAR_LINSHI   NUMBER; --临时值
  VAR_TIAOXIU_QUANTITY   NUMBER; --调休时数
  VAR_FUXIN_QUANTITY   NUMBER; --加班时数
  VAR_JIANSHU_QUANTITY   NUMBER; --减数（上班时间小于申请时间的差）
BEGIN

  BEGIN
    /*取员工所在组号,若无组信息则为'constant'*/
    SELECT GROUP_NO
      INTO VAR_GROUPNO
      FROM AR_EMP_GROUP
     WHERE PERSON_ID = IN_PERSON_ID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_GROUPNO := 'constant';
    WHEN OTHERS THEN
     DBMS_OUTPUT.PUT_LINE( '取员工分组信息错误,请检查设置');
      RETURN;
  END;

 declare   CURSOR CUR_AR_TEMP_OT IS
    /*取得临时表中的考勤项目为加班项目组的记录*/
      SELECT A.NO,
             A.ITEM_NO,
             A.FROM_TIME,
             A.TO_TIME,
             A.SHIFT_NO,
             A.AR_DATE_STR,
             A.DATE_TYPE,
             A.QUANTITY,
             C.CARD_FLAG,
             C.CARD_FROM_FLAG,
             C.CARD_TO_FLAG,
             C.APPLY_FLAG,
             C.APPLY_TYPE,
             C.APPLY_FULLDAY_VALUE,
             C.APPLY_CARD_PRIORITY,
             C.UNIT,
             C.UNIT_VALUE,
             B.ITEM_GROUP_CODE,
             A.TEMP_QUANTITY
        FROM AR_DETAIL_LASTMONTH_TEMP A, AR_ITEM B, AR_ITEM_PARAM C
       WHERE A.ITEM_NO = B.ITEM_NO
         AND B.ITEM_GROUP_CODE = '1433'
         AND C.CPNY_ID = IN_CPNY_ID
         AND A.ITEM_NO = C.ITEM_NO
         AND C.GROUP_NO =
             (SELECT DECODE(COUNT(*), 1, VAR_GROUPNO, 'constant')
                FROM AR_ITEM_PARAM AIP
               WHERE AIP.ITEM_NO = B.ITEM_NO
                 AND AIP.GROUP_NO = VAR_GROUPNO
                 AND AIP.CPNY_ID = IN_CPNY_ID);


    AR_TEMP_OT_ROW CUR_AR_TEMP_OT%ROWTYPE;

 BEGIN

 /***************************************循环项目为加班组的数据********************************/
      OPEN CUR_AR_TEMP_OT;
      LOOP
        FETCH CUR_AR_TEMP_OT
          INTO AR_TEMP_OT_ROW;

        EXIT WHEN CUR_AR_TEMP_OT%NOTFOUND;


         ---取得员工最近的上班的班次
       VAR_WORKSHIFTNO := GET_EMP_WORKSHIFTNO ( IN_PERSON_ID ,IN_AR_DATE_STR , IN_CPNY_ID );
      --  DBMS_OUTPUT.PUT_LINE('-------- 加班 取得员工最近的上班的班次-------'||VAR_WORKSHIFTNO);
        /*针对新的循环，重新取得真实的进出门时间(打卡时间)*/
        VAR_INTIME  := TO_DATE(TO_CHAR(IN_INTIME,'YYYY-MM-DD HH24:MI'),'YYYY-MM-DD HH24:MI');
           if VAR_INTIME is null or VAR_INTIME ='' then
               BEGIN
                    SELECT  MIN(R_TIME) into  VAR_INTIME FROM AR_MAC_RECORDS_LGECH   WHERE  PERSON_ID=IN_PERSON_ID
                    AND  DOOR_TYPE='IN' AND TO_CHAR( R_TIME,'YYYY/MM/DD')=IN_AR_DATE_STR;
                            EXCEPTION
                        WHEN NO_DATA_FOUND
                        THEN
                           VAR_INTIME := NULL;
                     END;
            end if ;

       VAR_OUTTIME := TO_DATE(TO_CHAR(IN_OUTTIME,'YYYY-MM-DD HH24:MI'),'YYYY-MM-DD HH24:MI');
        VAR_TEMP_QUANTITY:=0;
        VAR_APPLY_DEDUCT:=0;
        /**********************************加班组的项目参考打卡******************************/
    --     DBMS_OUTPUT.PUT_LINE('-------- 加班组的项目参考打卡-------');
        IF VAR_LOG_LEVEL > 0 THEN
          DBMS_OUTPUT.PUT_LINE('--------CH法人 处理加班组数据开始-------');

          DBMS_OUTPUT.PUT_LINE('VAR_INTIME: ' || TO_CHAR(VAR_INTIME, 'YYYY-MM-DD HH24:MI:SS'));
          DBMS_OUTPUT.PUT_LINE('VAR_OUTTIME: ' || TO_CHAR(VAR_OUTTIME,'YYYY-MM-DD HH24:MI:SS'));

           DBMS_OUTPUT.PUT_LINE('AR_TEMP_OT_ROW.CARD_FLAG: ' || AR_TEMP_OT_ROW.CARD_FLAG);
           DBMS_OUTPUT.PUT_LINE('AR_TEMP_OT_ROW.DATE_TYPE: ' || AR_TEMP_OT_ROW.DATE_TYPE);
           DBMS_OUTPUT.PUT_LINE('AR_TEMP_OT_ROW.APPLY_CARD_PRIORITY: ' || AR_TEMP_OT_ROW.APPLY_CARD_PRIORITY);
           DBMS_OUTPUT.PUT_LINE('---申请项目扣除时间----AR_TEMP_OT_ROW.QUANTITY: ' || AR_TEMP_OT_ROW.QUANTITY);
        END IF;
        --加班组项目是否参考打卡CARD_FLAG = 1参照打卡；CARD_FLAG = 0 不参照打卡
        /*******************************-1.********加班组的项目参考打卡************************************/
        IF AR_TEMP_OT_ROW.CARD_FLAG = 1 THEN
          /*如果实际的进出门时间都不存在，或者非平时加班缺少进出门时间，加班时间无效*/
          IF (VAR_INTIME IS NULL AND VAR_OUTTIME IS NULL) OR
             (AR_TEMP_OT_ROW.DATE_TYPE > 1 AND
             (VAR_INTIME IS NULL OR VAR_OUTTIME IS NULL)) THEN

            VAR_QUANTITY := 0;
          ELSE
              VAR_QUANTITY:=AR_TEMP_OT_ROW.TEMP_QUANTITY;
            /**********************打卡优先**********************/
            IF AR_TEMP_OT_ROW.APPLY_CARD_PRIORITY = 0 THEN

               /*平日类型*/
              IF AR_TEMP_OT_ROW.DATE_TYPE = 1440 THEN

                 --取出 当日加班的开始时间
                 SELECT TO_DATE(IN_AR_DATE_STR || ' ' ||
                      OT_TIME_START||':00' ,
                     'YYYY/MM/DD HH24:mi:ss') INTO VAR_OT_STARTTIME
                                             FROM  AR_SHIFT010
                                              WHERE  CPNY_ID = IN_CPNY_ID
                                                AND  SHIFT_NO = AR_TEMP_OT_ROW.SHIFT_NO
                                                AND  OT_TIME_START IS NOT NULL;

           SELECT  (VAR_OUTTIME - VAR_OT_STARTTIME)*24*60  INTO VAR_TEMP_QUANTITY FROM dual ;

                      VAR_QUANTITY:=VAR_TEMP_QUANTITY;



              /*非平日类型*/
              ELSE
                /*如果缺失进出门时间，加班时间无效*/
                IF VAR_INTIME IS NULL OR VAR_OUTTIME IS NULL THEN
                  VAR_QUANTITY := 0;
                ELSE
                   --ch周末加班 扣除分钟 中午扣60min  晚上扣30min
                   -- 根据进出门时间 判断非平日加班 用餐的时间（分钟）
                  VAR_APPLY_DEDUCT:= 0;
                ----  get_ot_deduct(VAR_INTIME , VAR_OUTTIME , VAR_WORKSHIFTNO, IN_AR_DATE_STR );

           --     DBMS_OUTPUT.PUT_LINE('VAR_APPLY_DEDUCT扣除周末加班用餐分钟 ' || VAR_APPLY_DEDUCT);
                   SELECT  (VAR_OUTTIME - VAR_INTIME )*24*60 - VAR_APPLY_DEDUCT  INTO VAR_TEMP_QUANTITY FROM dual ;
                  IF VAR_TEMP_QUANTITY < VAR_QUANTITY THEN
                            VAR_QUANTITY:=VAR_TEMP_QUANTITY;
                       END IF;
                  END IF;
              END IF;

            END IF;

            /*****************************申请优先**********************/
            IF AR_TEMP_OT_ROW.APPLY_CARD_PRIORITY = 1 THEN
               VAR_QUANTITY:=AR_TEMP_OT_ROW.TEMP_QUANTITY;

            END IF;

            /***************************取打卡与申请的交集************************/
            IF AR_TEMP_OT_ROW.APPLY_CARD_PRIORITY = 2 THEN
                       /*平日类型*/
              IF AR_TEMP_OT_ROW.DATE_TYPE = 1440 THEN
                 --取出 当日加班的开始时间
          IF VAR_LOG_LEVEL > 0 THEN
              DBMS_OUTPUT.PUT_LINE('AR_TEMP_OT_ROW.SHIFT_NO: ' || AR_TEMP_OT_ROW.SHIFT_NO);
           END IF ;
              BEGIN

                 SELECT TO_DATE(IN_AR_DATE_STR || ' ' ||
                       OT_TIME_START||':00' ,
                     'YYYY/MM/DD HH24:mi:ss') INTO VAR_OT_STARTTIME
                                             FROM  AR_SHIFT010
                                              WHERE  CPNY_ID = IN_CPNY_ID
                                                AND  SHIFT_NO = AR_TEMP_OT_ROW.SHIFT_NO
                                                AND  OT_TIME_START IS NOT NULL;
         --- DBMS_OUTPUT.PUT_LINE('OT_TIME_START: ' || TO_CHAR(VAR_OT_STARTTIME, 'YYYY-MM-DD HH24:MI:SS'));
                SELECT  (VAR_OUTTIME - VAR_OT_STARTTIME)*24*60  INTO VAR_TEMP_QUANTITY FROM dual ;
                IF VAR_TEMP_QUANTITY < VAR_QUANTITY THEN
                      VAR_QUANTITY:=VAR_TEMP_QUANTITY;
                 END IF;

          EXCEPTION
             WHEN NO_DATA_FOUND
               THEN
                 DBMS_OUTPUT.PUT_LINE('加班计算，人员数据可能有误 ');
                   VAR_TEMP_QUANTITY := 0 ;
                  IF VAR_TEMP_QUANTITY < VAR_QUANTITY THEN
                      VAR_QUANTITY:=VAR_TEMP_QUANTITY;
                  END IF;
               END;




              /*非平日类型*/
              ELSE
                /*如果缺失进出门时间，加班时间无效*/
                IF VAR_INTIME IS NULL OR VAR_OUTTIME IS NULL THEN
                  VAR_QUANTITY := 0;
                ELSE

                    --ch周末加班 扣除分钟 中午扣60min  晚上扣30min
                   -- 根据进出门时间 判断非平日加班 用餐的时间（分钟）
                  VAR_APPLY_DEDUCT:=  0;
                  ---get_ot_deduct(VAR_INTIME , VAR_OUTTIME , VAR_WORKSHIFTNO, IN_AR_DATE_STR );

            --    DBMS_OUTPUT.PUT_LINE('VAR_APPLY_DEDUCT扣除周末加班用餐分钟 ' || VAR_APPLY_DEDUCT);
                   SELECT  (VAR_OUTTIME - VAR_INTIME  )*24*60 - VAR_APPLY_DEDUCT  INTO VAR_TEMP_QUANTITY FROM dual ;
            --       DBMS_OUTPUT.PUT_LINE('VAR_TEMP_QUANTITY实际打卡总时数 ' || VAR_TEMP_QUANTITY);
             ---     DBMS_OUTPUT.PUT_LINE('VAR_QUANTITY申请实数: ' || VAR_QUANTITY);
                      IF VAR_TEMP_QUANTITY < VAR_QUANTITY THEN
                            VAR_QUANTITY:=VAR_TEMP_QUANTITY;
                       END IF;
                 END IF;
              END IF;
            END IF;
          END IF;
        /******************************-2.*********加班组的项目不参考打卡************************************/
        ELSE
             VAR_QUANTITY:=AR_TEMP_OT_ROW.TEMP_QUANTITY;
        END IF;

        /*更新加班组项目的加班时间(保留真实的申请开始结束时间)；同时扣除"申请扣除时间"*/
    --    DBMS_OUTPUT.PUT_LINE('--------扣除前的申请长度-------: ' || VAR_QUANTITY);
     IF AR_TEMP_OT_ROW.DATE_TYPE = 1440 THEN
      UPDATE AR_DETAIL_LASTMONTH_TEMP
           SET QUANTITY = DECODE(SIGN(VAR_QUANTITY - QUANTITY),
                                 1,
                                 VAR_QUANTITY - QUANTITY,
                                 0)
         WHERE NO = AR_TEMP_OT_ROW.NO;
            --AND (QUANTITY = 0 OR QUANTITY IS NULL);
       else
            UPDATE AR_DETAIL_LASTMONTH_TEMP
           SET QUANTITY = DECODE(SIGN(VAR_QUANTITY - QUANTITY),
                                 1,
                                 VAR_QUANTITY - QUANTITY,
                                 0),
                from_time=  VAR_INTIME, to_time=  VAR_OUTTIME
         WHERE NO = AR_TEMP_OT_ROW.NO;

      end if ;

      END LOOP;

 ---   DBMS_OUTPUT.PUT_LINE('--------CH法人  加班项目组数据循环结束------- ');
      /* ------CH法人  加班项目组数据循环结束*/
      CLOSE CUR_AR_TEMP_OT;


  ------------公司内 周末（法定）的付薪 计算扣除时间-------
     select  count(t.person_id) , sum(t.quantity)  into  VAR_D_COUNT,VAR_D_TOTAL
           from AR_DETAIL_LASTMONTH_TEMP  t where t.person_id=IN_PERSON_ID
          and t.ar_date_str=IN_AR_DATE_STR
          and t.item_no in ('141445','141446','141452');
    if VAR_D_COUNT > 0 then
      VAR_WORKSHIFTNO := GET_EMP_WORKSHIFTNO ( IN_PERSON_ID ,IN_AR_DATE_STR , IN_CPNY_ID );
      VAR_REAL_DEDUCT :=  get_ot_deduct(VAR_INTIME , VAR_OUTTIME , VAR_WORKSHIFTNO, IN_AR_DATE_STR );
      SELECT  (VAR_OUTTIME - VAR_INTIME  )*24*60 - VAR_REAL_DEDUCT  INTO VAR_REAL_QUANTITY FROM dual ;

      if VAR_D_COUNT =1 then
      ---当天有一条申请
           IF VAR_REAL_QUANTITY < VAR_D_TOTAL THEN
                   update AR_DETAIL_LASTMONTH_TEMP  t
                        set t.quantity = VAR_REAL_QUANTITY
                          where t.person_id=IN_PERSON_ID
                            and t.ar_date_str=IN_AR_DATE_STR
                            and t.item_no in ('141445','141446','141452')    ;
           END IF;

      else
        ---当天有多条申请
         IF VAR_REAL_QUANTITY < VAR_D_TOTAL THEN
           VAR_JIANSHU_QUANTITY := VAR_D_TOTAL - VAR_REAL_QUANTITY;
            BEGIN
                  select t.quantity into VAR_TIAOXIU_QUANTITY from  AR_DETAIL_LASTMONTH_TEMP  t
                            where t.person_id=IN_PERSON_ID
                                and t.ar_date_str=IN_AR_DATE_STR
                                and t.item_no ='141452' and rownum =1 ;  ---取出周末加班调休 ;

                 EXCEPTION
                      WHEN NO_DATA_FOUND
                      THEN
                         VAR_TIAOXIU_QUANTITY := 0 ;
                   END;
                if  VAR_TIAOXIU_QUANTITY - VAR_JIANSHU_QUANTITY > 0
                  then
                     update AR_DETAIL_LASTMONTH_TEMP  t
                        set t.quantity =VAR_TIAOXIU_QUANTITY - VAR_JIANSHU_QUANTITY
                          where t.person_id=IN_PERSON_ID
                            and t.ar_date_str=IN_AR_DATE_STR
                            and t.item_no ='141452'   ;

                else

                    delete from AR_DETAIL_LASTMONTH_TEMP  t where t.person_id=IN_PERSON_ID
                            and t.ar_date_str=IN_AR_DATE_STR
                            and t.item_no ='141452'   ;
                      BEGIN
                       select t.quantity into VAR_FUXIN_QUANTITY from  AR_DETAIL_LASTMONTH_TEMP  t
                            where t.person_id=IN_PERSON_ID
                                and t.ar_date_str=IN_AR_DATE_STR
                                and t.item_no ='141445' and rownum =1 ;

                        EXCEPTION
                      WHEN NO_DATA_FOUND
                      THEN
                         VAR_FUXIN_QUANTITY := 0 ;
                      END;


                    if VAR_FUXIN_QUANTITY + ( VAR_TIAOXIU_QUANTITY - VAR_JIANSHU_QUANTITY ) > 0
                     then
                      update AR_DETAIL_LASTMONTH_TEMP  t
                        set t.quantity =VAR_FUXIN_QUANTITY + ( VAR_TIAOXIU_QUANTITY - VAR_JIANSHU_QUANTITY )
                          where t.person_id=IN_PERSON_ID
                            and t.ar_date_str=IN_AR_DATE_STR
                            and t.item_no ='141445'   ;
                     else
                         delete from AR_DETAIL_LASTMONTH_TEMP  t where t.person_id=IN_PERSON_ID
                            and t.ar_date_str=IN_AR_DATE_STR
                            and t.item_no ='141445'   ;

                     end if ;
               end if;

           END IF;
      end if ;

    end if;

END;





end AR_DETAIL_LASTMONTH_OT_SPECIAL;
/

