CREATE OR REPLACE FUNCTION "GET_SHENGCHAN_OT_DEDUCT" (IN_INTIME  DATE,
                                           IN_OUTTIME DATE,
                                           IN_SHIFTNO  VARCHAR2 ,
                                           IN_AR_DATE_STR VARCHAR2)
  RETURN NUMBER IS
  VAR_DEDUCT           NUMBer;
  VAR_LUNCH_FROM_TIME  DATE;
  VAR_LUNCH_TO_TIME    DATE;
  VAR_DINNER_FROM_TIME DATE;
  VAR_DINNER_TO_TIME   DATE;




  /*
  根据进出门时间 和申请时间的交集 判断非平日加班 用餐的时间（分钟）  生产法人用 roby
  */
BEGIN


    /** BY:WANGQIANG  ADD  START*/
    IF  IN_SHIFTNO = 'TESHU' THEN
    VAR_DEDUCT :=0;
     RETURN VAR_DEDUCT;
    END IF;
     /** BY:WANGQIANG  ADD  END*/


    if IN_SHIFTNO in ('218279','218290','218291') then
      RETURN 0;
    end if ;

          -- -取得 班次的用餐时间 仅适用于分段班次
           SELECT  MIN(END_DAY_OFFSET +
                           TO_DATE(IN_AR_DATE_STR || ' ' ||
                                   TO_CHAR(A.TO_TIME, 'HH24:mi:ss'),
                                   'YYYY/MM/DD HH24:mi:ss')) LUNCH_FROM_TIME,

                       Max(begin_DAY_OFFSET +
                           TO_DATE(IN_AR_DATE_STR || ' ' ||
                                   TO_CHAR(A.FROM_TIME, 'HH24:mi:ss'),
                                   'YYYY/MM/DD HH24:mi:ss'))      LUNCH_TO_TIME ,
                          MAX(END_DAY_OFFSET +
                           TO_DATE(IN_AR_DATE_STR || ' ' ||
                                   TO_CHAR(A.TO_TIME, 'HH24:mi:ss'),
                                   'YYYY/MM/DD HH24:mi:ss')) DINNER_FROM_TIME,
                       DECODE(MAX(B.OT_TIME_START),
                              NULL,
                              MAX(END_DAY_OFFSET +
                                  TO_DATE(IN_AR_DATE_STR || ' ' ||
                                          TO_CHAR(A.TO_TIME, 'HH24:mi:ss'),
                                          'YYYY/MM/DD HH24:mi:ss')),
                              MAX(END_DAY_OFFSET +
                                  TO_DATE(IN_AR_DATE_STR || ' ' || B.OT_TIME_START,
                                          'YYYY/MM/DD HH24:mi:ss'))

                              ) DINNER_TO_TIME
                     INTO   VAR_LUNCH_FROM_TIME,
                           VAR_LUNCH_TO_TIME,
                           VAR_DINNER_FROM_TIME,
                           VAR_DINNER_TO_TIME
                  FROM AR_SHIFT020 A, AR_SHIFT010 B
                 WHERE B.SHIFT_NO = A.SHIFT_NO
                   AND A.SHIFT_NO =IN_SHIFTNO
                 GROUP BY A.ITEM_NO;

  if IN_SHIFTNO = '218518'then
    -----------沈阳周末加班 扣吃饭时间是从13点开始
   SELECT  MIN(END_DAY_OFFSET +
                           TO_DATE(IN_AR_DATE_STR || ' ' ||
                                   TO_CHAR(A.TO_TIME, 'HH24:mi:ss'),
                                   'YYYY/MM/DD HH24:mi:ss')) LUNCH_FROM_TIME,

                       Max(begin_DAY_OFFSET +
                           TO_DATE(IN_AR_DATE_STR || ' ' ||
                                   '13:00:00',
                                   'YYYY/MM/DD HH24:mi:ss'))      LUNCH_TO_TIME ,
                          MAX(END_DAY_OFFSET +
                           TO_DATE(IN_AR_DATE_STR || ' ' ||
                                   TO_CHAR(A.TO_TIME, 'HH24:mi:ss'),
                                   'YYYY/MM/DD HH24:mi:ss')) DINNER_FROM_TIME,
                       DECODE(MAX(B.OT_TIME_START),
                              NULL,
                              MAX(END_DAY_OFFSET +
                                  TO_DATE(IN_AR_DATE_STR || ' ' ||
                                          TO_CHAR(A.TO_TIME, 'HH24:mi:ss'),
                                          'YYYY/MM/DD HH24:mi:ss')),
                              MAX(END_DAY_OFFSET +
                                  TO_DATE(IN_AR_DATE_STR || ' ' || B.OT_TIME_START,
                                          'YYYY/MM/DD HH24:mi:ss'))

                              ) DINNER_TO_TIME
                     INTO   VAR_LUNCH_FROM_TIME,
                           VAR_LUNCH_TO_TIME,
                           VAR_DINNER_FROM_TIME,
                           VAR_DINNER_TO_TIME
                  FROM AR_SHIFT020 A, AR_SHIFT010 B
                 WHERE B.SHIFT_NO = A.SHIFT_NO
                   AND A.SHIFT_NO =IN_SHIFTNO
                 GROUP BY A.ITEM_NO;




  end if ;

 if IN_SHIFTNO = '218343'then
    -----------QH技能职常白班 晚饭不扣时间
       SELECT  MIN(END_DAY_OFFSET +
                           TO_DATE(IN_AR_DATE_STR || ' ' ||
                                   TO_CHAR(A.TO_TIME, 'HH24:mi:ss'),
                                   'YYYY/MM/DD HH24:mi:ss')) LUNCH_FROM_TIME,

                       Max(begin_DAY_OFFSET +
                           TO_DATE(IN_AR_DATE_STR || ' ' ||
                                   TO_CHAR(A.FROM_TIME, 'HH24:mi:ss'),
                                   'YYYY/MM/DD HH24:mi:ss'))      LUNCH_TO_TIME ,
                          MAX(END_DAY_OFFSET +
                           TO_DATE(IN_AR_DATE_STR || ' ' ||
                                   '17:30:00',
                                   'YYYY/MM/DD HH24:mi:ss')) DINNER_FROM_TIME,
                       DECODE(MAX(B.OT_TIME_START),
                              NULL,
                              MAX(END_DAY_OFFSET +
                                  TO_DATE(IN_AR_DATE_STR || ' ' ||
                                          TO_CHAR(A.TO_TIME, 'HH24:mi:ss'),
                                          'YYYY/MM/DD HH24:mi:ss')),
                              MAX(END_DAY_OFFSET +
                                  TO_DATE(IN_AR_DATE_STR || ' ' || B.OT_TIME_START,
                                          'YYYY/MM/DD HH24:mi:ss'))

                              ) DINNER_TO_TIME
                     INTO   VAR_LUNCH_FROM_TIME,
                           VAR_LUNCH_TO_TIME,
                           VAR_DINNER_FROM_TIME,
                           VAR_DINNER_TO_TIME
                  FROM AR_SHIFT020 A, AR_SHIFT010 B
                 WHERE B.SHIFT_NO = A.SHIFT_NO
                   AND A.SHIFT_NO =IN_SHIFTNO
                 GROUP BY A.ITEM_NO;
  end if ;

   VAR_DEDUCT:=0;--用餐时间初始化

      IF IN_INTIME <= VAR_LUNCH_FROM_TIME AND IN_OUTTIME >= VAR_LUNCH_TO_TIME then
       --进门时间小于等于用中午餐开始时间 并且 出门时间大于等于中午用餐结束时间 扣除60min （跨中午）
          ---   DBMS_OUTPUT.PUT_LINE('     --进门时间小于等于用中午餐开始时间 并且 出门时间大于等于中午用餐结束时间 扣除60min （跨中午） ');
             SELECT  (VAR_LUNCH_TO_TIME - VAR_LUNCH_FROM_TIME )*24*60 + VAR_DEDUCT  INTO VAR_DEDUCT FROM dual ;
      END IF ;
      IF IN_INTIME < VAR_LUNCH_FROM_TIME AND IN_OUTTIME < VAR_LUNCH_TO_TIME AND IN_OUTTIME > VAR_LUNCH_FROM_TIME then
     ---  DBMS_OUTPUT.PUT_LINE('  --进门时间小于用中午餐开始时间 并且 出门时间小于中午用餐结束时间 并且出门时间大于午餐开始时间');
         -- 出门时间-用餐开始时间
            SELECT  (IN_OUTTIME - VAR_LUNCH_FROM_TIME )*24*60 + VAR_DEDUCT  INTO VAR_DEDUCT FROM dual ;
      END IF ;
      IF  IN_INTIME > VAR_LUNCH_FROM_TIME AND IN_OUTTIME > VAR_LUNCH_TO_TIME AND IN_INTIME < VAR_LUNCH_TO_TIME then
       ---  DBMS_OUTPUT.PUT_LINE(' --进门时间大于用中午餐开始时间 并且 出门时间大于中午用餐结束时间 并且 进门时间小于午餐结束时间');
         -- 用餐开结束时间 - 进门时间
           SELECT  (VAR_LUNCH_TO_TIME - IN_INTIME  )*24*60 + VAR_DEDUCT  INTO VAR_DEDUCT FROM dual ;
      END IF ;
      IF  IN_INTIME <= VAR_DINNER_FROM_TIME AND IN_OUTTIME >= VAR_DINNER_TO_TIME then
        --- DBMS_OUTPUT.PUT_LINE('  --进门时间小于等于用晚餐开始时间 并且 出门时间大于等于晚餐结束时间 扣除30min （跨晚上）');

       SELECT   (VAR_DINNER_TO_TIME - VAR_DINNER_FROM_TIME )*24*60  + VAR_DEDUCT  INTO VAR_DEDUCT FROM dual ;

      END IF ;
      IF IN_INTIME < VAR_DINNER_FROM_TIME AND IN_OUTTIME < VAR_DINNER_TO_TIME AND IN_OUTTIME > VAR_DINNER_FROM_TIME then
       ---  DBMS_OUTPUT.PUT_LINE(' --进门时间小于用晚餐开始时间 并且 出门时间小于晚上餐结束时间 并且出门时间大于晚餐开始时间');
         -- 出门时间-用餐开始时间
           SELECT  (IN_OUTTIME - VAR_DINNER_FROM_TIME )*24*60 + VAR_DEDUCT  INTO VAR_DEDUCT FROM dual ;
      END IF ;
      IF  IN_INTIME > VAR_DINNER_FROM_TIME AND IN_OUTTIME > VAR_DINNER_TO_TIME AND IN_INTIME < VAR_DINNER_TO_TIME then
       ---  DBMS_OUTPUT.PUT_LINE(' --进门时间大于晚餐开始时间 并且 出门时间大于晚餐结束时间 并且 进门时间小于 晚餐结束时间');
         -- 用餐开结束时间 - 进门时间
          SELECT  (VAR_DINNER_TO_TIME - IN_INTIME  )*24*60 + VAR_DEDUCT  INTO VAR_DEDUCT FROM dual ;
      END IF;
  -- DBMS_OUTPUT.PUT_LINE('未处理扣除时间'||round(VAR_DEDUCT ,3));

  --最大，最小化
    IF round(VAR_DEDUCT ,3)<= 0 THEN
      VAR_DEDUCT:=0;
    END IF;
    IF round(VAR_DEDUCT ,3)>= 90 AND round(VAR_DEDUCT ,3)< 91 THEN
       VAR_DEDUCT:=90;
    END IF;

    IF round(VAR_DEDUCT ,3)>60 and  round(VAR_DEDUCT ,3)< 90 THEN
       VAR_DEDUCT:=60;
    END IF;
    IF round(VAR_DEDUCT ,3)> 91 THEN
      VAR_DEDUCT:=VAR_DEDUCT;
    END IF;

  --  DBMS_OUTPUT.PUT_LINE('处理后扣除时间'||VAR_DEDUCT);
  RETURN VAR_DEDUCT;
END;
/

