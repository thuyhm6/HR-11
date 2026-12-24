CREATE OR REPLACE FUNCTION "GET_AR_LLASTMONTH_LASTDAY" (in_cpny_id VARCHAR2, in_person_id VARCHAR2)
   RETURN VARCHAR2
IS
   v_START_DAY                            DATE;
   V_END_DAY                              DATE;
   v_BEGIN_MONTH_OFFSET                   NUMBER ;
   v_END_MONTH_OFFSET                     NUMBER ;

   v_start_count                          NUMBER :=0;
   v_end_count                            NUMBER :=0;

   in_ddate                               DATE;
   in_stat_no                             VARCHAR2(10);
   v_date_str                             VARCHAR2 (10) ;
   v_year                                 VARCHAR2 (4) ;
   v_month                                VARCHAR2 (2) ;

/******************************************************************************
   NAME    :    -- GET_AR_LLASTMONTH_LASTDAY
   PURPOSE :    -- 依据当前日期,得到当前考勤周期的上上个周期的最后一天
   IMPUT   :    -- in_ddate 日期,  IN_CPNY_ID 公司ID
   OUTPUT  :    -- none
   Author  :    -- LUFENG
   CreateDate : -- 2014-07-26 21:57:33
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
******************************************************************************/

BEGIN
   in_ddate := TO_DATE(TO_CHAR(add_months(sysdate,-2),'YYYY/MM/DD'),'YYYY/MM/DD');
   SELECT TO_CHAR(in_ddate, 'YYYY') INTO v_year FROM DUAL;
   SELECT TO_CHAR(in_ddate, 'MM') INTO v_month FROM DUAL;

   select max(sta.stat_no)
     into in_stat_no
     from ar_statistic_emptype sta, hr_employee he
    where he.emp_type_code = sta.emp_type_code
      and sta.cpny_id = in_cpny_id
      and he.person_id = in_person_id;

   /*dbms_output.put_line('---------in_ddate----------'||to_char(in_ddate,'yyyy-mm-dd'));
   dbms_output.put_line('---------v_year----------'||v_year);
   dbms_output.put_line('---------v_month----------'||v_month);
   dbms_output.put_line('---------in_stat_no----------'||in_stat_no);*/
   --先判断待考勤日应该在什么范围
   --1.以待考勤日的月份为考勤区间的开始月判断
   SELECT COUNT(*)
      INTO v_start_count
      FROM (SELECT TO_DATE(v_year || '/' || v_month || '/' || A.START_DAY,
                           'YYYY/MM/DD') START_DAY,
                   DECODE(A.END_DAY,
                          '31',
                          TO_DATE(TO_CHAR(LAST_DAY(add_months(TO_DATE(v_year || '/' || v_month,
                                                                      'YYYY/MM'),
                                                              A.END_MONTH_OFFSET)),
                                          'YYYY/MM/DD'),
                                  'YYYY/MM/DD'),
                          TO_DATE(TO_CHAR(add_months(TO_DATE(v_year || '/' || v_month || '/' ||
                                                             A.END_DAY,
                                                             'YYYY/MM/DD'),
                                                     A.END_MONTH_OFFSET),
                                          'YYYY/MM/DD'),
                                  'YYYY/MM/DD')) END_DAY,
                   A.BEGIN_MONTH_OFFSET,
                   A.END_MONTH_OFFSET
              FROM AR_STATISTIC_DATE A, AR_STATISTIC_DATE_PARAM B
             WHERE A.STAT_NO = B.STAT_NO
               AND a.stat_no = in_stat_no
               AND B.CPNY_ID = in_cpny_id
               AND in_ddate BETWEEN
                   TO_DATE(v_year || '/' || v_month || '/' || A.START_DAY,
                           'YYYY/MM/DD') AND
                   DECODE(A.END_DAY,
                          '31',
                          TO_DATE(TO_CHAR(LAST_DAY(add_months(TO_DATE(v_year || '/' || v_month,
                                                                      'YYYY/MM'),
                                                              A.END_MONTH_OFFSET)),
                                          'YYYY/MM/DD'),
                                  'YYYY/MM/DD'),
                          TO_DATE(TO_CHAR(add_months(TO_DATE(v_year || '/' || v_month || '/' ||
                                                             A.END_DAY,
                                                             'YYYY/MM/DD'),
                                                     A.END_MONTH_OFFSET),
                                          'YYYY/MM/DD'),
                                  'YYYY/MM/DD'))
               AND in_ddate BETWEEN B.START_DATE AND B.END_DATE
               AND ROWNUM = 1) TT;
    --2.以待考勤日的月份为考勤区间的结束月判断
    SELECT COUNT(*)
      INTO v_end_count
      FROM (SELECT TO_DATE(TO_CHAR(add_months(TO_DATE(v_year || '/' ||
                                                      v_month || '/' ||
                                                      A.START_DAY,
                                                      'YYYY/MM/DD'),
                                              to_number(A.END_MONTH_OFFSET) * -1),
                                   'YYYY/MM/DD'),
                           'YYYY/MM/DD') START_DAY,
                   DECODE(A.END_DAY,
                          '31',
                          TO_DATE(TO_CHAR(LAST_DAY(TO_DATE(v_year || '/' ||
                                                           v_month,
                                                           'YYYY/MM')),
                                          'YYYY/MM/DD'),
                                  'YYYY/MM/DD'),
                          TO_DATE(v_year || '/' || v_month || '/' ||
                                  A.END_DAY,
                                  'YYYY/MM/DD')) END_DAY,
                   A.BEGIN_MONTH_OFFSET,
                   A.END_MONTH_OFFSET
              FROM AR_STATISTIC_DATE A, AR_STATISTIC_DATE_PARAM B
             WHERE A.STAT_NO = B.STAT_NO
               AND a.stat_no = in_stat_no
               AND B.CPNY_ID = in_cpny_id
               AND in_ddate BETWEEN TO_DATE(TO_CHAR(add_months(TO_DATE(v_year || '/' ||
                                                                       v_month || '/' ||
                                                                       A.START_DAY,
                                                                       'YYYY/MM/DD'),
                                                               to_number(A.END_MONTH_OFFSET) * -1),
                                                    'YYYY/MM/DD'),
                                            'YYYY/MM/DD') AND
                   DECODE(A.END_DAY,
                          '31',
                          TO_DATE(TO_CHAR(LAST_DAY(TO_DATE(v_year || '/' ||
                                                           v_month,
                                                           'YYYY/MM')),
                                          'YYYY/MM/DD'),
                                  'YYYY/MM/DD'),
                          TO_DATE(v_year || '/' || v_month || '/' ||
                                  A.END_DAY,
                                  'YYYY/MM/DD'))
               AND in_ddate BETWEEN B.START_DATE AND B.END_DATE
               AND ROWNUM = 1) TT;

   --如果 v_start_count > 0 则证明考勤区间应以待考勤日的月份为开始月份
   IF v_start_count > 0 THEN
      BEGIN
        SELECT TO_DATE(v_year || '/' || v_month || '/' || A.START_DAY,
                       'YYYY/MM/DD') START_DAY,
               DECODE(A.END_DAY,
                          '31',
                          TO_DATE(TO_CHAR(LAST_DAY(add_months(TO_DATE(v_year || '/' || v_month,
                                                                      'YYYY/MM'),
                                                              A.END_MONTH_OFFSET)),
                                          'YYYY/MM/DD'),
                                  'YYYY/MM/DD'),
                          TO_DATE(TO_CHAR(add_months(TO_DATE(v_year || '/' || v_month || '/' ||
                                                             A.END_DAY,
                                                             'YYYY/MM/DD'),
                                                     A.END_MONTH_OFFSET),
                                          'YYYY/MM/DD'),
                                  'YYYY/MM/DD')) END_DAY,
               A.BEGIN_MONTH_OFFSET,
               A.END_MONTH_OFFSET
          INTO v_START_DAY,
               V_END_DAY,
               v_BEGIN_MONTH_OFFSET,
               v_END_MONTH_OFFSET
          FROM AR_STATISTIC_DATE A, AR_STATISTIC_DATE_PARAM B
         WHERE A.STAT_NO = B.STAT_NO
           AND a.stat_no = in_stat_no
           AND B.CPNY_ID = in_cpny_id
           AND in_ddate BETWEEN
               TO_DATE(v_year || '/' || v_month || '/' || A.START_DAY,
                       'YYYY/MM/DD') AND
               DECODE(A.END_DAY,
                          '31',
                          TO_DATE(TO_CHAR(LAST_DAY(add_months(TO_DATE(v_year || '/' || v_month,
                                                                      'YYYY/MM'),
                                                              A.END_MONTH_OFFSET)),
                                          'YYYY/MM/DD'),
                                  'YYYY/MM/DD'),
                          TO_DATE(TO_CHAR(add_months(TO_DATE(v_year || '/' || v_month || '/' ||
                                                             A.END_DAY,
                                                             'YYYY/MM/DD'),
                                                     A.END_MONTH_OFFSET),
                                          'YYYY/MM/DD'),
                                  'YYYY/MM/DD'))
           AND in_ddate BETWEEN B.START_DATE AND B.END_DATE
           AND ROWNUM = 1;
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          V_END_DAY := in_ddate;
        WHEN OTHERS THEN
          V_END_DAY := in_ddate;
      END;
  --如果 v_end_count > 0 则证明考勤区间应以待考勤日的月份为开始月份
   ELSIF v_end_count > 0  THEN
     BEGIN
       SELECT TO_DATE(TO_CHAR(add_months(TO_DATE(v_year || '/' || v_month || '/' ||
                                                 A.START_DAY,
                                                 'YYYY/MM/DD'),
                                         to_number(A.END_MONTH_OFFSET) * -1),
                              'YYYY/MM/DD'),
                      'YYYY/MM/DD') START_DAY,
              DECODE(A.END_DAY,
                     '31',
                     TO_DATE(TO_CHAR(LAST_DAY(TO_DATE(v_year || '/' ||
                                                      v_month,
                                                      'YYYY/MM')),
                                     'YYYY/MM/DD'),
                             'YYYY/MM/DD'),
                     TO_DATE(v_year || '/' || v_month || '/' || A.END_DAY,
                             'YYYY/MM/DD')) END_DAY,
              A.BEGIN_MONTH_OFFSET,
              A.END_MONTH_OFFSET
         INTO v_START_DAY,
              V_END_DAY,
              v_BEGIN_MONTH_OFFSET,
              v_END_MONTH_OFFSET
         FROM AR_STATISTIC_DATE A, AR_STATISTIC_DATE_PARAM B
        WHERE A.STAT_NO = B.STAT_NO
          AND a.stat_no = in_stat_no
          AND B.CPNY_ID = in_cpny_id
          AND in_ddate BETWEEN
              TO_DATE(TO_CHAR(add_months(TO_DATE(v_year || '/' || v_month || '/' ||
                                                 A.START_DAY,
                                                 'YYYY/MM/DD'),
                                         to_number(A.END_MONTH_OFFSET) * -1),
                              'YYYY/MM/DD'),
                      'YYYY/MM/DD') AND
              DECODE(A.END_DAY,
                     '31',
                     TO_DATE(TO_CHAR(LAST_DAY(TO_DATE(v_year || '/' ||
                                                      v_month,
                                                      'YYYY/MM')),
                                     'YYYY/MM/DD'),
                             'YYYY/MM/DD'),
                     TO_DATE(v_year || '/' || v_month || '/' || A.END_DAY,
                             'YYYY/MM/DD'))
          AND in_ddate BETWEEN B.START_DATE AND B.END_DATE
          AND ROWNUM = 1;
         EXCEPTION
          WHEN NO_DATA_FOUND THEN
            V_END_DAY := in_ddate;
          WHEN OTHERS THEN
            V_END_DAY := in_ddate;
        END;

   END IF;
   --因为暂时没有规定考勤月最终是以考勤区间的开始时间的月份为考勤月，也未规定是以考勤区间的结束时间的月份未考勤月
   --因此，此处暂定为后者，可按需求进行更正
   --dbms_output.put_line('---------v_START_DAY----------'||to_char(v_START_DAY,'YYYY/MM/DD'));
   --dbms_output.put_line('---------V_END_DAY----------'||to_char(V_END_DAY,'YYYY/MM/DD'));

   v_date_str := to_char(V_END_DAY,'yyyy-mm-dd');--获取上上个考勤区间的最后一天

   RETURN v_date_str;
END GET_AR_LLASTMONTH_LASTDAY;
/

