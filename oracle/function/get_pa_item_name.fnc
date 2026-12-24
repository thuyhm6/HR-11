CREATE OR REPLACE FUNCTION "GET_PA_ITEM_NAME" (
   in_pa_item_id        VARCHAR2,--薪资项目ID
   in_cpny_id            VARCHAR2--法人cpny_id
)
   RETURN VARCHAR2
IS
   var_item_name   varchar(30);
/******************************************************************************
   NAME    :    -- GET_PA_ITEM_NAME
   PURPOSE :    -- 根据薪资项目ID查询该薪资项目的名称
   IMPUT   :    -- in_pa_item_id 薪资项目ID, IN_CPNY_ID 公司ID
   OUTPUT  :    -- none
   Author  :    -- lufeng
   CreateDate : -- 2013-09-22 11:07:52
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

******************************************************************************/
BEGIN
   BEGIN
      select min(item_name) item_name
        into var_item_name
        from (select cal.item_no,
                     cal.item_id,
                     cal.alias_name item_name,
                     'paCal' paType,
                     5 ordernum
                from (SELECT T.PARAM_NO,
                             T.ITEM_NO,
                             PI.ITEM_ID,
                             SY.CONTENT ALIAS_NAME,
                             T.BONUS_RELEVANCE_FLAG,
                             T.CALCU_ORDER,
                             T.PRICISION,
                             T.CARRY_BIT,
                             T.CPNY_ID,
                             SY0.CONTENT CPNY_NAME,
                             T.APPLY_TYPE,
                             SY1.CONTENT APPLY_TYPE_NAME
                        FROM PA_ITEM_PARAM  T,
                             PA_ITEM        PI,
                             SY_GLOBAL_NAME SY,
                             HR_COMPANY     HR,
                             SY_GLOBAL_NAME SY0,
                             SY_GLOBAL_NAME SY1
                       WHERE T.ITEM_NO = PI.ITEM_NO
                         AND T.ITEM_NO = SY.NO(+)
                         AND SY.LANGUAGE(+) = 'zh'
                         AND T.CPNY_ID = HR.CPNY_ID
                         AND HR.CPNY_NO = SY0.NO(+)
                         AND SY0.LANGUAGE = 'zh'
                         AND T.APPLY_TYPE = SY1.NO(+)
                         AND SY1.LANGUAGE(+) = 'zh'
                         and t.cpny_id = in_cpny_id) cal
              union all
              select pai.PARAM_ITEM_NO item_no,
                     pai.param_item_id item_id,
                     pai.alias_name item_name,
                     'paInput' paType,
                     4 ordernum
                from (SELECT T.PARAM_NO,
                             T.DISTINCT_FIELD,
                             T.DISTINCT_FIELD_2ND,
                             T.PARAM_ITEM_NO,
                             T.DEFAULT_VAL,
                             PI.PARAM_ITEM_ID,
                             SY3.CONTENT ALIAS_NAME,
                             T.CPNY_ID,
                             SY1.CONTENT DISTINCT_FIELD_NAME,
                             SY2.CONTENT DISTINCT_FIELD_2ND_NAME,
                             SY0.CONTENT CPNY_NAME
                        FROM PA_PARAM_ITEM_PARAM T,
                             PA_PARAM_ITEM       PI,
                             HR_COMPANY          HR,
                             SY_GLOBAL_NAME      SY0,
                             SY_GLOBAL_NAME      SY1,
                             SY_GLOBAL_NAME      SY2,
                             SY_GLOBAL_NAME      SY3,
                             PA_DISTINCT_LIST    PA1,
                             PA_DISTINCT_LIST    PA2
                       WHERE T.PARAM_ITEM_NO = PI.PARAM_ITEM_NO
                         AND T.CPNY_ID = HR.CPNY_ID
                         AND HR.CPNY_NO = SY0.NO(+)
                         AND SY0.LANGUAGE(+) = 'zh'
                         AND T.DISTINCT_FIELD = PA1.DISTINCT_FIELD(+)
                         AND T.CPNY_ID = PA1.CPNY_ID(+)
                         AND PA1.ID = SY1.NO(+)
                         AND SY1.LANGUAGE = 'zh'
                         AND T.DISTINCT_FIELD_2ND = PA2.DISTINCT_FIELD(+)
                         AND T.CPNY_ID = PA2.CPNY_ID(+)
                         AND PA2.ID = SY2.NO(+)
                         AND SY2.LANGUAGE(+) = 'zh'
                         AND T.PARAM_ITEM_NO = SY3.NO(+)
                         AND SY3.LANGUAGE(+) = 'zh'
                         and t.cpny_id = in_cpny_id) pai
              union all
              select bas.item_no,
                     bas.item_id,
                     bas.ALIAS_NAME item_name,
                     'paBasic' paType,
                     3 ordernum
                from (SELECT T.PARAM_NO,
                             T.ITEM_NO,
                             T.CPNY_ID,
                             SY0.CONTENT AS CPNY_NAME,
                             T.DISTINCT_FIELD,
                             T.DISTINCT_FIELD_2ND,
                             SY1.CONTENT AS DISTINCT_FIELD_NAME,
                             SY2.CONTENT AS DISTINCT_FIELD_2ND_NAME,
                             T.DEFAULT_VAL,
                             SY3.CONTENT AS ALIAS_NAME,
                             PBI.ITEM_ID
                        FROM PA_BASIC_ITEM_PARAM T,
                             PA_BASIC_ITEM       PBI,
                             HR_COMPANY          H,
                             PA_DISTINCT_LIST    PA1,
                             PA_DISTINCT_LIST    PA2,
                             SY_GLOBAL_NAME      SY0,
                             SY_GLOBAL_NAME      SY1,
                             SY_GLOBAL_NAME      SY2,
                             SY_GLOBAL_NAME      SY3
                       WHERE T.ITEM_NO = PBI.ITEM_NO
                         AND T.CPNY_ID = H.CPNY_ID
                         AND H.CPNY_NO = SY0.NO(+)
                         AND SY0.LANGUAGE(+) = 'zh'
                         AND T.DISTINCT_FIELD = PA1.DISTINCT_FIELD(+)
                         AND T.CPNY_ID = PA1.CPNY_ID(+)
                         AND PA1.ID = SY1.NO(+)
                         AND SY1.LANGUAGE(+) = 'zh'
                         AND T.DISTINCT_FIELD_2ND = PA2.DISTINCT_FIELD(+)
                         AND T.CPNY_ID = PA2.CPNY_ID(+)
                         AND PA2.ID = SY2.NO(+)
                         AND SY2.LANGUAGE(+) = 'zh'
                         AND T.ITEM_NO = SY3.NO(+)
                         AND SY3.LANGUAGE(+) = 'zh'
                         and t.cpny_id = in_cpny_id) bas
              union all
              select ini.param_item_no item_no,
                     ini.param_id item_id,
                     ini.alias_name item_name,
                     'insInput' paType,
                     2 ordernum
                from (SELECT T.PARAM_NO,
                             T.PARAM_ITEM_NO,
                             SY0.CONTENT AS CPNY_NAME,
                             T.DISTINCT_FIELD,
                             T.DISTINCT_FIELD_2ND,
                             SY1.CONTENT DISTINCT_FIELD_NAME,
                             SY2.CONTENT DISTINCT_FIELD_2ND_NAME,
                             T.DEFAULT_VAL,
                             SY3.CONTENT ALIAS_NAME,
                             IPI.PARAM_ID,
                             T.CPNY_ID
                        FROM IS_PARAM_ITEM_PARAM T,
                             IS_PARAM_ITEM       IPI,
                             HR_COMPANY          HR,
                             SY_GLOBAL_NAME      SY0,
                             SY_GLOBAL_NAME      SY1,
                             SY_GLOBAL_NAME      SY2,
                             SY_GLOBAL_NAME      SY3,
                             PA_DISTINCT_LIST    PA1,
                             PA_DISTINCT_LIST    PA2
                       WHERE T.PARAM_ITEM_NO = IPI.PARAM_ITEM_NO
                         AND T.CPNY_ID = HR.CPNY_ID
                         AND HR.CPNY_NO = SY0.NO(+)
                         AND SY0.LANGUAGE(+) = 'zh'
                         AND T.DISTINCT_FIELD = PA1.DISTINCT_FIELD(+)
                         AND T.CPNY_ID = PA1.CPNY_ID(+)
                         AND PA1.ID = SY1.NO(+)
                         AND SY1.LANGUAGE(+) = 'zh'
                         AND T.DISTINCT_FIELD_2ND = PA2.DISTINCT_FIELD(+)
                         AND T.CPNY_ID = PA2.CPNY_ID(+)
                         AND PA2.ID = SY2.NO(+)
                         AND SY2.LANGUAGE(+) = 'zh'
                         AND T.PARAM_ITEM_NO = SY3.NO(+)
                         AND SY3.LANGUAGE(+) = 'zh'
                         and t.cpny_id = in_cpny_id) ini
              union all
              select inc.item_no,
                     inc.item_id,
                     inc.alias_name item_name,
                     'insCal' paType,
                     1 ordernum
                from (SELECT T.PARAM_NO,
                             T.ITEM_NO,
                             T.CPNY_ID,
                             SY0.CONTENT CPNY_NAME,
                             SY1.CONTENT ALIAS_NAME,
                             T.PA_RELEVANCE_FLAG,
                             T.CALCU_ORDER,
                             T.PRICISION,
                             T.CARRY_BIT,
                             II.ITEM_ID
                        FROM IS_ITEM_PARAM  T,
                             IS_ITEM        II,
                             HR_COMPANY     HR,
                             SY_GLOBAL_NAME SY0,
                             SY_GLOBAL_NAME SY1
                       WHERE T.CPNY_ID = HR.CPNY_ID
                         AND HR.CPNY_NO = SY0.NO(+)
                         AND SY0.LANGUAGE = 'zh'
                         AND T.ITEM_NO = II.ITEM_NO
                         AND T.ITEM_NO = SY1.NO(+)
                         AND SY1.LANGUAGE = 'zh'
                         and t.cpny_id = in_cpny_id) inc) tt
       where item_id = in_pa_item_id;
        EXCEPTION
           WHEN NO_DATA_FOUND
        THEN
           var_item_name := null;
        END;

   --如果对应项目没有数据，则默认为0
   IF var_item_name IS NULL THEN
      var_item_name := in_pa_item_id;
   END IF;

   RETURN var_item_name;
END ;
/

