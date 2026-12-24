CREATE OR REPLACE FUNCTION "GET_EAT_OT_DEDUCT_OT_APPLY" (
                                             in_type_str varchar2,--日期区分 statr/END
                                             IN_SELECT_STIME  varchar2,--选择开始时间
                                            IN_SELECT_TIME  varchar2,--选择开结束时间
                                           IN_OUTTIME varchar2,--当天班次下班小时时间
                                           IN_SHIFTNO  VARCHAR2 ,--班次号
                                           IN_FROM_TIME VARCHAR2,--班次开始时间
                                           IN_TO_TIME VARCHAR2,--班次结束时间
                                           IN_AR_DATE_STR VARCHAR2--考勤日期
                                           )
  RETURN DATE IS
  VAR_DEDUCT           NUMBER :=0;
  VAR_LUNCH_FROM_TIME  DATE;
  VAR_LUNCH_TO_TIME    DATE;
  VAR_DINNER_FROM_TIME DATE;
  VAR_DINNER_TO_TIME   DATE;
  VAR_DATE_TYPE        VARCHAR2(50);
  VAR_START_TIME       DATE;
  VAR_END_TIME         DATE;
  VAR_NEXT_SHIFT_NO    VARCHAR2(50);
  VAR_TWENTY_FOUR_TIME DATE;
  VAR_SELECT_DATE      DATE:=TO_DATE(IN_TO_TIME,'YYYY/MM/DD HH24:MI:SS');
  VAR_SELECT_SDATE      DATE:=TO_DATE(IN_FROM_TIME,'YYYY/MM/DD HH24:MI:SS');
  VAR_FLAG      NUMBER:=0;
  VAR_OT_LENGTH NUMBER:=0;
  VAR_REMAINDER NUMBER:=0;
  VAR_DEOCDE_MIN NUMBER:=0;



  /*
  根据进出门时间 和申请时间的交集 判断          平日加班 用餐的时间（分钟）  生产法人用 roby
  */
BEGIN


       --查询此班次对用的日期类型
       SELECT T.DATATYPE INTO VAR_DATE_TYPE FROM AR_SHIFT010 T WHERE T.SHIFT_NO=  IN_SHIFTNO;



       --查询出扣除时间，可能是多条数据
       DECLARE
       CURSOR DEOCDE_TIME IS
       SELECT TT.BEGIN_DAY_OFFSET +
              to_date(IN_AR_DATE_STR || ' ' || TT.BREAK_START_TIME,
                      'YYYY/MM/DD HH24:MI') FROM_TIME,
              TT.END_DAY_OFFSET +
              to_date(IN_AR_DATE_STR || ' ' || TT.BREAK_END_TIME,
                      'YYYY/MM/DD HH24:MI') TO_TIME
         FROM ar_shift_break_time TT
        WHERE TT.SHIFT_NO = IN_SHIFTNO
          AND TT.DATE_TYPE = VAR_DATE_TYPE
          ORDER BY TT.ORDERNO;
       DATE_ROW DEOCDE_TIME%ROWTYPE;
       BEGIN
       OPEN DEOCDE_TIME;
       LOOP
      FETCH DEOCDE_TIME
        INTO DATE_ROW;

      EXIT WHEN DEOCDE_TIME%NOTFOUND;
      --计算出选择小时所在天
      IF VAR_DATE_TYPE = '1440' THEN--平日
          IF TO_DATE(IN_SELECT_TIME,'HH24:MI') > TO_DATE(IN_OUTTIME,'HH24:MI') THEN
          VAR_SELECT_DATE := TO_DATE(IN_AR_DATE_STR || IN_SELECT_TIME,'YYYY/MM/DD HH24:MI');
         ELSE
            VAR_SELECT_DATE := TO_DATE(IN_AR_DATE_STR || IN_SELECT_TIME,'YYYY/MM/DD HH24:MI') + 1;
         END IF;
       ELSE--非平日
          IF TO_DATE(IN_SELECT_TIME,'HH24:MI') > TO_DATE(SUBSTR(IN_FROM_TIME,12,5),'HH24:MI') THEN
          VAR_SELECT_DATE := TO_DATE(IN_AR_DATE_STR || IN_SELECT_TIME,'YYYY/MM/DD HH24:MI');
         ELSE
            VAR_SELECT_DATE := TO_DATE(IN_AR_DATE_STR || IN_SELECT_TIME,'YYYY/MM/DD HH24:MI') + 1;
         END IF;
       END IF;

      --如果是平日的话，
      IF VAR_DATE_TYPE = '1440' THEN
         VAR_SELECT_SDATE:= TO_DATE(IN_TO_TIME,'YYYY/MM/DD HH24:MI:SS');
         /*判断选择时间于扣除时间是否存在交际
         --1.如果选择时间大于等于扣除结束时间，则，扣除小时数 为 扣除的开始与结束之间的小时数
         --2.如果选择时间小于等于扣除结束时间，则，扣除小时数 为 选择时间与下班时间之间的小时数*/--跳出循环
         --1:
         IF VAR_SELECT_DATE >= DATE_ROW.TO_TIME THEN

         VAR_DEDUCT:= VAR_DEDUCT + (DATE_ROW.TO_TIME- DATE_ROW.FROM_TIME) *24;

         elsif   VAR_SELECT_DATE < DATE_ROW.TO_TIME AND VAR_SELECT_DATE < DATE_ROW.FROM_TIME THEN

         VAR_DEDUCT:= VAR_DEDUCT + 0;

         elsif VAR_SELECT_DATE >= DATE_ROW.FROM_TIME then--选择结束时间是否大于扣除开始时间
               --计算出选择结束时间与扣除时间之间的分钟数
              VAR_DEOCDE_MIN := ( VAR_SELECT_DATE - DATE_ROW.FROM_TIME)*24 *60;

         END IF;
      ELSE
      VAR_SELECT_SDATE:=  TO_DATE(IN_AR_DATE_STR || IN_SELECT_STIME,'YYYY/MM/DD HH24:MI');
      --不是平日
      /*
      周末与节假日 开始月结束时间都能选择
      1：选择开始时间 小于 扣除开始时间，并且选择结束时间大于等于扣除结束时间 ，则: 扣除小时数 为 扣除的开始与结束之间的小时数
      2：选择开始时间 小于 扣除开始时间，并且选择结束时间小于扣除结束时间 ，则: 扣除小时数 为 选择的开始与结束之间的小时数 ---跳出循环
      3： 选择开始时间大于等于 扣除开始时间，并且择结束时间小于扣除结束时间
      */
      VAR_SELECT_SDATE:=TO_DATE(IN_AR_DATE_STR || IN_SELECT_STIME,'YYYY/MM/DD HH24:MI');

        IF  VAR_SELECT_SDATE <= DATE_ROW.FROM_TIME AND VAR_SELECT_DATE >= DATE_ROW.TO_TIME THEN
             VAR_DEDUCT:= VAR_DEDUCT + (DATE_ROW.TO_TIME- DATE_ROW.FROM_TIME) *24;
        ELSIF  VAR_SELECT_SDATE <= DATE_ROW.FROM_TIME AND VAR_SELECT_DATE <= DATE_ROW.TO_TIME AND VAR_SELECT_DATE  >= DATE_ROW.FROM_TIME THEN

                VAR_DEOCDE_MIN:= ( VAR_SELECT_DATE - DATE_ROW.FROM_TIME ) *24 * 60;

        ELSIF VAR_SELECT_SDATE >= DATE_ROW.FROM_TIME AND VAR_SELECT_SDATE < DATE_ROW.TO_TIME  AND VAR_SELECT_DATE >=  DATE_ROW.TO_TIME THEN
               VAR_DEOCDE_MIN:= ( DATE_ROW.TO_TIME -VAR_SELECT_SDATE ) *24 * 60;
        ELSIF VAR_SELECT_SDATE  > DATE_ROW.FROM_TIME and VAR_SELECT_DATE  > DATE_ROW.FROM_TIME THEN
              VAR_DEDUCT := VAR_DEDUCT +0;
        END IF;


      END IF ;




END LOOP;


    CLOSE DEOCDE_TIME;
  END;
 -- DBMS_OUTPUT.PUT_LINE('选择开始时间 '|| to_char(VAR_SELECT_SDATE,'YYYY/MM/DD HH24:MI:SS'));
 --DBMS_OUTPUT.PUT_LINE('选择结束时间 '|| to_char(VAR_SELECT_DATE,'YYYY/MM/DD HH24:MI:SS'));
    --取2个时间点之间的分钟
   select  mod (( VAR_SELECT_DATE - VAR_SELECT_SDATE)*24 *60 - VAR_DEOCDE_MIN ,60) into  VAR_REMAINDER from dual;
   if VAR_REMAINDER > 30 then
      --VAR_REMAINDER := VAR_REMAINDER -30;
       if  VAR_REMAINDER -30 >=15 then
          VAR_OT_LENGTH:= TRUNC(( VAR_SELECT_DATE - VAR_SELECT_SDATE)*24 - VAR_DEOCDE_MIN/60) +1;
        ELSE
         VAR_OT_LENGTH:= TRUNC(( VAR_SELECT_DATE - VAR_SELECT_SDATE)*24 - VAR_DEOCDE_MIN/60) + 0.5;
       end if;
   ELSIF VAR_REMAINDER = 30 then
          VAR_OT_LENGTH:= TRUNC(( VAR_SELECT_DATE - VAR_SELECT_SDATE)*24  - VAR_DEOCDE_MIN/60) + 0.5;
   ELSIF VAR_REMAINDER < 30 then
        if  VAR_REMAINDER -15 >=0 then
          VAR_OT_LENGTH:= TRUNC(( VAR_SELECT_DATE - VAR_SELECT_SDATE)*24  - VAR_DEOCDE_MIN/60) +0.5;
        ELSE
         VAR_OT_LENGTH:= TRUNC(( VAR_SELECT_DATE - VAR_SELECT_SDATE)*24  - VAR_DEOCDE_MIN/60) ;
       end if;
   end if;
  VAR_OT_LENGTH:=   VAR_OT_LENGTH -   VAR_DEDUCT ;

IF in_type_str = 'START' THEN
   RETURN VAR_SELECT_SDATE;
   ELSE
    RETURN VAR_SELECT_DATE;
   END IF;
END;
/

