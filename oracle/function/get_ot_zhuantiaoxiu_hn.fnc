CREATE OR REPLACE FUNCTION "GET_OT_ZHUANTIAOXIU_HN" (IN_PINGSHI NUMBER,IN_ZHOUMO NUMBER,IN_FADING NUMBER)
   RETURN NUMBER
IS
   var_result   NUMBER;
BEGIN
  /*   废
  当月自动转换调休时数(HN 汇总)
  平时+周末+法定加班大于36小时，月考勤生成时自动把多出的周末加班转为调休()
  平时20+周末15+法定20 + 追溯平+周+法
如果平时+法定大于36 周末加班自动转为结果  =15
平时10+周末15+法定20  + 追溯平+周+法
如果平时+ 法定 小于36 则 再加上周末补齐36 剩余大于36的部分 为结果 10+15+20-36=9

   IF(IN_PINGSHI+IN_FADING) >=36 THEN
     var_result:=IN_ZHOUMO;
     RETURN  var_result ;

   ELSE
       if IN_PINGSHI + IN_FADING + IN_ZHOUMO > 36 then

	          var_result:= IN_PINGSHI + IN_FADING + IN_ZHOUMO - 36;
       else
             var_result:= 0;
       end if;

      RETURN  var_result ;
   END IF ;
*/
--- 新
   /* 2015/1/20 需求
      法定 > 0
          re 转调休= 平 + 法 + 周 -36
      法定 <= 0
          平日 + 周末 >36
            平时 > 36
                re 调=周末
             平时 < 36
                 re 调= 平日 + 周末 - 36
          平日 + 周末 <=36
             re 调=0


   */
    if IN_FADING > 0 then
        var_result:= IN_PINGSHI + IN_FADING + IN_ZHOUMO - 36;
	  else
        if IN_PINGSHI + IN_ZHOUMO > 36 then
            if IN_PINGSHI >= 36 then
	               var_result:=  IN_ZHOUMO ;
            else
                 var_result:= IN_PINGSHI +  IN_ZHOUMO - 36;
            end if;
	       else
               var_result:=0;
         end if;
    end if;


   RETURN var_result;
END GET_OT_ZHUANTIAOXIU_HN;
/

