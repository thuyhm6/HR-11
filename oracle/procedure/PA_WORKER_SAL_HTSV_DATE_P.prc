CREATE OR REPLACE PROCEDURE PA_WORKER_SAL_HTSV_DATE_P (IN_PAY_SCHEDULE_NO IN NUMBER, --支付计划号 | Mã kế hoạch trả lương (PA_PAY_SCHEDULE)
                                                                                      IN_PAY_DATE IN VARCHAR2, --支付日期 | Ngày trả lương - CHỈ dùng để in log, không tham gia tính toán
                                                                                      IN_HR_END_DATE  IN VARCHAR2--发令结束日期 | Mốc ngày (YYYY/MM/DD) để tính thâm niên.
                                                                                      -- LƯU Ý: caller PA_MONTH_CAL_DATE_P đang truyền VAR_DATE_START (= PA_PAY_SCHEDULE.AR_START_DATE, ĐẦU kỳ công),
                                                                                      --        không phải ngày kết thúc như tên tham số -> thâm niên tính tại ngày đầu kỳ công.
                                                                                                     )
  AUTHID CURRENT_USER IS
  /* [2026/10/14] Bản tính lương THEO NGÀY dành riêng cho dự án mới HVV-VHR (START_DATE/END_DATE + PRORATE_TYPE).
     Bản gốc PA_WORKER_SALARY_TABLE_HTSV_P giữ nguyên cho dự án cũ Hanwha_HTSV (dùng chung database). */
  /******************************************************************************
     NAME:       PA_WORKER_SAL_HTSV_DATE_P
     PURPOSE:    HTSV 职级Worker的 基本工资、交通补贴、工龄补助、满勤奖
                     根据员工的入职日期和发令结束日期的获取工龄 使用工龄匹配PA_WORKER_SALARY_TABLE表进行取值

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2018/01/30   Esprince       1. Created this procedure.

  ******************************************************************************/
  /*============================================================================================
    PHÂN TÍCH NGHIỆP VỤ (chú thích tiếng Việt)
    --------------------------------------------------------------------------------------------
    0. KHÁC BIỆT SO VỚI PA_WORKER_SAL_EMP_DATE_P
       - Bản này chạy HÀNG LOẠT cho TẤT CẢ Worker trong kế hoạch lương (không có tham số IN_PERSON_ID),
         được gọi từ PA_MONTH_CAL_DATE_P (tính lương cả kỳ). Bản EMP chạy cho 1 nhân viên
         (gọi từ PA_MONTH_CAL_FOR_EMP_DATE_P - tính lại lương cá nhân).
       - DELETE xóa toàn bộ dòng BEFORE_CAL của CPNY 'HTSV' (mọi nhân viên, mọi kỳ).
       - Có thêm log chi tiết số dòng + thời gian từng lệnh INSERT (LOG_INS, DBMS_APPLICATION_INFO).
       - Logic chọn mức theo thâm niên, ánh xạ PARAM_NO và quy tắc chống trùng GIỐNG HỆT bản EMP.

    1. MỤC ĐÍCH
       Với nhân viên cấp Worker của pháp nhân HTSV (HR_EMPLOYEE.POST_GRADE_NO IN '90000325','90000382'),
       tự động lấy MỨC CHUẨN của 4 hạng mục lương từ bảng PA_WORKER_SALARY_TABLE theo THÂM NIÊN
       và ghi vào bảng tham số PA_PARAM_DATA (CREATED_BY = 'BEFORE_CAL').
       => Procedure này KHÔNG tính ra tiền lương cuối cùng. Nó chỉ chuẩn bị "giá trị tham số"
          (RETURN_VALUE) có hiệu lực theo ngày START_DATE..END_DATE; việc chia tỷ lệ theo ngày công
          (PRORATE_TYPE) và tính công thức lương do PA_MONTH_CAL_DATE_P đảm nhận.

    2. LUỒNG XỬ LÝ
       B1. Lấy kỳ công AR_START_DATE..AR_END_DATE của kế hoạch lương -> V_PERIOD_START..V_PERIOD_END.
       B2. Xóa toàn bộ dòng PA_PARAM_DATA do procedure sinh trước đó (BEFORE_CAL) của CPNY HTSV.
       B3. Duyệt từng dòng PA_WORKER_SALARY_TABLE (ACTIVITY=1) có khoảng hiệu lực giao với kỳ công,
           sắp theo DIVISION rồi EFF_START_DATE.
       B4. Mỗi DIVISION ứng với một khoảng thâm niên. Mỗi lệnh INSERT ... SELECT xử lý MỘT LẦN cho tất cả
           Worker có thâm niên rơi vào khoảng đó (chỉ insert hạng mục có giá trị > 0), rồi ghi log.
       B5. COMMIT, in tổng số dòng + thời gian chạy.

    3. CÁCH TÍNH THÂM NIÊN
       T = MONTHS_BETWEEN( IN_HR_END_DATE , NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED) )
           + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)
       - [2026/12/05] Cộng thêm EXCEPTIONAL_SENIORITY (số THÁNG thâm niên của lần làm việc trước) cho
         nhân viên cũ nghỉ việc rồi quay lại. VD: vào lại 01/11/2026, mốc tính 01/12/2026 -> 1 tháng,
         EXCEPTIONAL_SENIORITY = 10 -> T = 11 -> rơi vào DIVISION 4 (6 <= T < 12) thay vì DIVISION 2.
         NULL được coi là 0 (nhân viên không có thâm niên cũ -> kết quả như trước).
       - Ưu tiên ngày bắt đầu làm Worker (WORKER_DATE_STARTED), nếu NULL thì lấy ngày vào công ty (DATE_STARTED).
       - T là số tháng (có phần lẻ), so sánh theo bảng:
           DIVISION  1 : Thử việc  - không xét T (áp cho mọi Worker)
           DIVISION  2 : 0  <  T <  3        DIVISION  7 : 36 <= T < 48
           DIVISION  3 : 3  <= T <  6        DIVISION  8 : 48 <= T < 60
           DIVISION  4 : 6  <= T < 12        DIVISION  9 : 60 <= T < 72
           DIVISION  5 : 12 <= T < 24        DIVISION 10 : T >= 72
           DIVISION  6 : 24 <= T < 36

    4. ÁNH XẠ CỘT PA_WORKER_SALARY_TABLE -> PA_PARAM_DATA.PARAM_NO
           Cột              | Hạng mục              | DIVISION 1 (thử việc) | DIVISION 2..10
           BASIC            | Lương cơ bản          | PARAM_NO = 2          | PARAM_NO = 1
           (*) [2026/12/06] Nhân viên có EXCEPTIONAL_SENIORITY > 0: PARAM_NO = 2 (lương thử việc) lấy BASIC của
               DIVISION theo thâm niên (= mức PARAM_NO = 1) thay vì BASIC của DIVISION 1 - xem khối cuối vòng lặp.
           TRANSPORTATION   | Phụ cấp đi lại        | PARAM_NO = 4          | PARAM_NO = 5
           LONG_ATTENDANCE  | Phụ cấp thâm niên     | PARAM_NO = 6          | PARAM_NO = 6
           FULL_ATTEND      | Thưởng chuyên cần     | PARAM_NO = 7          | PARAM_NO = 7

    5. QUY TẮC CHỐNG TRÙNG (mệnh đề NOT IN trong mỗi INSERT)
       Không insert cho nhân viên đã có dòng PA_PARAM_DATA cùng PARAM_NO giao với kỳ công, trong đó:
       - Dòng nhập tay / nguồn khác (CREATED_BY <> 'BEFORE_CAL') => LUÔN được ưu tiên, chặn insert tự động
         (kể cả khi chỉ giao một phần kỳ).
       - Dòng BEFORE_CAL vừa sinh ở vòng lặp trước => chỉ chặn khi trùng khoảng ngày với dòng hiện tại,
         để một DIVISION đổi mức giữa kỳ (nhiều dòng nối tiếp) vẫn insert đủ các khoảng.

    6. ĐIỂM CẦN LƯU Ý / RỦI RO (giữ nguyên logic, chỉ ghi nhận)
       a) DIVISION 1 không lọc thâm niên và được duyệt TRƯỚC (ORDER BY DIVISION). Nếu dòng DIVISION 1 có
          FULL_ATTEND / LONG_ATTENDANCE > 0 thì PARAM 7 / 6 của MỌI Worker sẽ lấy theo mức thử việc,
          còn dòng của DIVISION thâm niên tương ứng bị NOT IN chặn. PARAM 2, 4 (thử việc) cũng luôn được
          ghi cho mọi Worker - công thức lương phải tự dùng tỷ lệ ngày thử việc để quyết định có tính hay không.
       b) Thâm niên chỉ tính tại MỘT mốc (IN_HR_END_DATE). Nếu nhân viên vượt ngưỡng (vd. đủ 12 tháng)
          giữa kỳ thì không chia 2 mức trong kỳ - cả kỳ hưởng một mức.
       c) DIVISION 2 dùng điều kiện T > 0: nhân viên có ngày bắt đầu >= mốc tính (T <= 0) sẽ KHÔNG có
          PARAM 1/5 (chỉ có các tham số của DIVISION 1).
          (Nhân viên quay lại có EXCEPTIONAL_SENIORITY > 0 thì T > 0 nên không bị ảnh hưởng.)
       d) Nếu DIVISION là kiểu chuỗi thì ORDER BY sẽ xếp '10' trước '2' - cần đảm bảo cột là NUMBER.
       e) Hardcode CPNY_ID = 'HTSV' và POST_GRADE_NO '90000325','90000382'.
       f) START_MONTH/END_MONTH vẫn được ghi kèm để tương thích dữ liệu cũ; logic mới dựa vào START_DATE/END_DATE.
       g) Procedure tự COMMIT - không rollback được cùng transaction của caller.
       h) DELETE không lọc theo kỳ/nhân viên: chạy cho một kế hoạch lương sẽ xóa cả dữ liệu BEFORE_CAL
          của kế hoạch/nhân viên khác (kể cả dòng do bản EMP vừa sinh). Nếu 2 kế hoạch lương HTSV chạy
          song song có thể xóa dữ liệu của nhau.
  ============================================================================================*/
  VAR_LOG_FLAG       NUMBER :=1; -- 1 = in log qua DBMS_OUTPUT
  -- Kỳ hiệu lực tham số lương = kỳ công AR_START_DATE..AR_END_DATE của kế hoạch trả lương
  -- [2026/12/04] Thay PA_GET_PERIOD_DATE_F (kỳ HR) - gán ở đầu BEGIN, trước khi mở CUS_ITEM
  V_PERIOD_START     DATE;
  V_PERIOD_END       DATE;
  -- [2026/12/06] Khoảng thâm niên [V_SEN_MIN, V_SEN_MAX) của DIVISION đang duyệt - dùng cho PARAM_NO = 2 của nhân viên có thâm niên cũ
  V_SEN_MIN          NUMBER;
  V_SEN_MAX          NUMBER;
  -- Worker工资Table游标
   -- [2026/11/17] Lọc theo START_DATE/END_DATE: lấy các dòng có hiệu lực giao với kỳ lương.
   --   Một DIVISION có thể có nhiều dòng trong kỳ (đổi mức lương giữa tháng) -> insert đủ các dòng,
   --   PA_MONTH_CAL_DATE_P gộp theo PRORATE_TYPE. Dòng chưa có ngày thì quy đổi từ tháng.
   --   EFF_START_DATE/EFF_END_DATE = ngày hiệu lực thực tế của dòng bảng lương:
   --     ưu tiên START_DATE/END_DATE; nếu NULL thì đổi START_MONTH/END_MONTH sang ngày đầu/cuối kỳ HTSV.
   --     EFF_END_DATE NULL = còn hiệu lực vô thời hạn.
   CURSOR CUS_ITEM IS
     SELECT T.*
       FROM (SELECT PWST.*,
                    NVL(PWST.START_DATE, PA_GET_PERIOD_DATE_F(PWST.START_MONTH, 'HTSV', 'S')) EFF_START_DATE,
                    NVL(PWST.END_DATE,
                        CASE WHEN TRIM(PWST.END_MONTH) IS NOT NULL
                             THEN PA_GET_PERIOD_DATE_F(PWST.END_MONTH, 'HTSV', 'E') END) EFF_END_DATE
               FROM PA_WORKER_SALARY_TABLE PWST
              WHERE PWST.ACTIVITY = 1) T
      WHERE T.EFF_START_DATE <= V_PERIOD_END
        AND NVL(T.EFF_END_DATE, DATE '9999-12-31') >= V_PERIOD_START
   ORDER BY T.DIVISION, T.EFF_START_DATE;

  -- Log số dòng insert + thời gian chạy của từng lệnh
  V_T_BEGIN          PLS_INTEGER := DBMS_UTILITY.GET_TIME; -- mốc bắt đầu cả procedure (1/100 giây)
  V_T_STEP           PLS_INTEGER := DBMS_UTILITY.GET_TIME; -- mốc bắt đầu lệnh hiện tại
  V_TOTAL_ROWS       NUMBER := 0;                          -- tổng số dòng đã insert

  /* Ghi log sau mỗi lệnh INSERT: phải truyền SQL%ROWCOUNT ngay sau lệnh INSERT.
     - DBMS_OUTPUT: xem sau khi procedure chạy xong (SQL Developer / PL/SQL Developer).
     - DBMS_APPLICATION_INFO: xem realtime khi đang chạy:
         SELECT SID, MODULE, ACTION, CLIENT_INFO FROM V$SESSION WHERE MODULE = 'PA_WORKER_SAL_HTSV_DATE_P'; */
  PROCEDURE LOG_INS(P_DIVISION IN NUMBER, P_PARAM_NO IN NUMBER, P_ROWS IN NUMBER) IS
    V_MSG VARCHAR2(400);
  BEGIN
    V_TOTAL_ROWS := V_TOTAL_ROWS + NVL(P_ROWS, 0);
    V_MSG := 'DIVISION=' || P_DIVISION || ' PARAM_NO=' || P_PARAM_NO
             || ' -> INSERT ' || NVL(P_ROWS, 0) || ' rows, '
             || TO_CHAR((DBMS_UTILITY.GET_TIME - V_T_STEP) / 100, 'FM999990.00') || 's'
             || ' (tong: ' || V_TOTAL_ROWS || ')';
    IF VAR_LOG_FLAG = 1 THEN
      DBMS_OUTPUT.PUT_LINE(TO_CHAR(SYSDATE, 'HH24:MI:SS') || ' ' || V_MSG);
    END IF;
    DBMS_APPLICATION_INFO.SET_ACTION(SUBSTR('DIV ' || P_DIVISION || ' PARAM ' || P_PARAM_NO, 1, 32));
    DBMS_APPLICATION_INFO.SET_CLIENT_INFO(SUBSTR(V_MSG, 1, 64));
    V_T_STEP := DBMS_UTILITY.GET_TIME; -- reset mốc cho lệnh tiếp theo
  END LOG_INS;

BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  DBMS_OUTPUT.ENABLE(5000000);
  DBMS_APPLICATION_INFO.SET_MODULE('PA_WORKER_SAL_HTSV_DATE_P', 'START');

  -- B1. Lấy kỳ công của kế hoạch lương (phải gán TRƯỚC khi mở cursor CUS_ITEM vì cursor dùng 2 biến này)
  SELECT TRUNC(PPS.AR_START_DATE), TRUNC(PPS.AR_END_DATE)
    INTO V_PERIOD_START, V_PERIOD_END
    FROM PA_PAY_SCHEDULE PPS
   WHERE PPS.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
     AND PPS.ACTIVITY = 1;

  IF VAR_LOG_FLAG = 1 THEN
     DBMS_OUTPUT.PUT_LINE('IN_PAY_SCHEDULE_NO = '||IN_PAY_SCHEDULE_NO);
     DBMS_OUTPUT.PUT_LINE('IN_PAY_DATE = '||IN_PAY_DATE);
     DBMS_OUTPUT.PUT_LINE('IN_HR_END_DATE = '||IN_HR_END_DATE);
  END IF;
  --清除掉之前的插入过的数据
  -- B2. Xóa dữ liệu tự sinh (BEFORE_CAL) lần trước -> chạy lại nhiều lần vẫn cho kết quả nhất quán.
  --     Không động tới dòng nhập tay (CREATED_BY khác 'BEFORE_CAL').
  --     Lưu ý: xóa của MỌI nhân viên HTSV, mọi kỳ (không lọc PAY_SCHEDULE / PERSON_ID) - xem mục 6h.
  V_T_STEP := DBMS_UTILITY.GET_TIME;
  DELETE FROM PA_PARAM_DATA PPD
            WHERE PPD.CPNY_ID = 'HTSV'
               AND PPD.CREATED_BY = 'BEFORE_CAL';
  IF VAR_LOG_FLAG = 1 THEN
     DBMS_OUTPUT.PUT_LINE(TO_CHAR(SYSDATE, 'HH24:MI:SS') || ' DELETE BEFORE_CAL -> ' || SQL%ROWCOUNT || ' rows, '
                          || TO_CHAR((DBMS_UTILITY.GET_TIME - V_T_STEP) / 100, 'FM999990.00') || 's');
  END IF;
  V_T_STEP := DBMS_UTILITY.GET_TIME;

  -- B3/B4. Duyệt từng dòng bảng lương Worker. MỌI khối INSERT bên dưới cùng một khuôn:
  --   INSERT PA_PARAM_DATA (PARAM_NO = hạng mục, RETURN_VALUE = mức chuẩn, START/END_DATE = hiệu lực của dòng bảng lương)
  --   FROM PA_PAY_OBJECT     : nhân viên phải thuộc đối tượng trả lương của kế hoạch IN_PAY_SCHEDULE_NO
  --   IN  (HR_EMPLOYEE ...)  : là Worker HTSV + thâm niên (MONTHS_BETWEEN + EXCEPTIONAL_SENIORITY) rơi vào khoảng của DIVISION (áp cho nhiều người cùng lúc)
  --   NOT IN (PA_PARAM_DATA) : chưa có dòng cùng PARAM_NO giao kỳ công (xem mục 5 phần phân tích đầu file)
  --   LOG_INS(...)           : ghi số dòng vừa insert (SQL%ROWCOUNT) + thời gian của lệnh.
  FOR ITEM_ROW IN CUS_ITEM LOOP
    --插入Probation的数据  >>> [DIVISION 1] THỬ VIỆC: KHÔNG lọc theo thâm niên -> áp cho MỌI Worker (ghi PARAM 2,4 riêng cho thử việc; PARAM 6,7 dùng chung mã)
    IF ITEM_ROW.DIVISION = 1 THEN
      IF ITEM_ROW.BASIC > 0 THEN
        --插入试用基本工资标准  -> Lương cơ bản THỬ VIỆC (cột BASIC) => PARAM_NO = 2
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,2,PPO.PERSON_ID,
                         ITEM_ROW.BASIC,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        -- [2026/12/06] Nhân viên CÓ thâm niên cũ (EXCEPTIONAL_SENIORITY > 0) không lấy lương thử việc của DIVISION 1,
                        --   mà lấy BASIC theo DIVISION thâm niên (khối PARAM_NO = 2 ở cuối vòng lặp)
                        AND NVL(HRE.EXCEPTIONAL_SENIORITY, 0) <= 0
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 2
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 2, SQL%ROWCOUNT);

      END IF;
      IF ITEM_ROW.FULL_ATTEND > 0 THEN
        --插入满勤奖标准  -> Thưởng chuyên cần (cột FULL_ATTEND) => PARAM_NO = 7
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,7,PPO.PERSON_ID,
                         ITEM_ROW.FULL_ATTEND,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 7
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 7, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.TRANSPORTATION > 0 THEN
        --插入交通补贴标准试用  -> Phụ cấp đi lại THỬ VIỆC (cột TRANSPORTATION) => PARAM_NO = 4
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,4,PPO.PERSON_ID,
                         ITEM_ROW.TRANSPORTATION,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 4
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 4, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.LONG_ATTENDANCE > 0 THEN
        --插入工龄补贴标准  -> Phụ cấp thâm niên (cột LONG_ATTENDANCE) => PARAM_NO = 6
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,6,PPO.PERSON_ID,
                         ITEM_ROW.LONG_ATTENDANCE,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 6
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 6, SQL%ROWCOUNT);
      END IF;
    --插入 2-3Months 的数据  >>> [DIVISION 2] Thâm niên T: 0 < T < 3 tháng (comment gốc "2-3Months" KHÔNG khớp điều kiện thực tế)
    ELSIF ITEM_ROW.DIVISION = 2 THEN
      IF ITEM_ROW.BASIC > 0 THEN
        --插入基本工资标准  -> Lương cơ bản (cột BASIC) => PARAM_NO = 1
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,1,PPO.PERSON_ID,
                         ITEM_ROW.BASIC,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) > 0
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 3
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 1
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 1, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.FULL_ATTEND > 0 THEN
        --插入满勤奖标准  -> Thưởng chuyên cần (cột FULL_ATTEND) => PARAM_NO = 7
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,7,PPO.PERSON_ID,
                         ITEM_ROW.FULL_ATTEND,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) > 0
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 3
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 7
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 7, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.TRANSPORTATION > 0 THEN
        --插入交通补贴标准  -> Phụ cấp đi lại (cột TRANSPORTATION) => PARAM_NO = 5
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,5,PPO.PERSON_ID,
                         ITEM_ROW.TRANSPORTATION,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) > 0
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 3
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 5
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 5, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.LONG_ATTENDANCE > 0 THEN
        --插入工龄补贴标准  -> Phụ cấp thâm niên (cột LONG_ATTENDANCE) => PARAM_NO = 6
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,6,PPO.PERSON_ID,
                         ITEM_ROW.LONG_ATTENDANCE,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) > 0
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 3
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 6
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 6, SQL%ROWCOUNT);
      END IF;

    --插入 4-6Months 的数据  >>> [DIVISION 3] Thâm niên T: 3 <= T < 6 tháng
    ELSIF ITEM_ROW.DIVISION = 3 THEN
      IF ITEM_ROW.BASIC > 0 THEN
        --插入基本工资标准  -> Lương cơ bản (cột BASIC) => PARAM_NO = 1
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,1,PPO.PERSON_ID,
                         ITEM_ROW.BASIC,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 3
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 6
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 1
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 1, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.FULL_ATTEND > 0 THEN
        --插入满勤奖标准  -> Thưởng chuyên cần (cột FULL_ATTEND) => PARAM_NO = 7
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,7,PPO.PERSON_ID,
                         ITEM_ROW.FULL_ATTEND,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 3
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 6
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 7
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 7, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.TRANSPORTATION > 0 THEN
        --插入交通补贴标准  -> Phụ cấp đi lại (cột TRANSPORTATION) => PARAM_NO = 5
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,5,PPO.PERSON_ID,
                         ITEM_ROW.TRANSPORTATION,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 3
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 6
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 5
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 5, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.LONG_ATTENDANCE > 0 THEN
        --插入工龄补贴标准  -> Phụ cấp thâm niên (cột LONG_ATTENDANCE) => PARAM_NO = 6
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,6,PPO.PERSON_ID,
                         ITEM_ROW.LONG_ATTENDANCE,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 3
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 6
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 6
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 6, SQL%ROWCOUNT);
      END IF;
    --插入 7-12Months 的数据  >>> [DIVISION 4] Thâm niên T: 6 <= T < 12 tháng
    ELSIF ITEM_ROW.DIVISION = 4 THEN
      IF ITEM_ROW.BASIC > 0 THEN
        --插入基本工资标准  -> Lương cơ bản (cột BASIC) => PARAM_NO = 1
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,1,PPO.PERSON_ID,
                         ITEM_ROW.BASIC,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 6
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 12
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 1
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 1, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.FULL_ATTEND > 0 THEN
        --插入满勤奖标准  -> Thưởng chuyên cần (cột FULL_ATTEND) => PARAM_NO = 7
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,7,PPO.PERSON_ID,
                         ITEM_ROW.FULL_ATTEND,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 6
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 12
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 7
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 7, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.TRANSPORTATION > 0 THEN
        --插入交通补贴标准  -> Phụ cấp đi lại (cột TRANSPORTATION) => PARAM_NO = 5
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,5,PPO.PERSON_ID,
                         ITEM_ROW.TRANSPORTATION,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 6
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 12
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 5
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 5, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.LONG_ATTENDANCE > 0 THEN
        --插入工龄补贴标准  -> Phụ cấp thâm niên (cột LONG_ATTENDANCE) => PARAM_NO = 6
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,6,PPO.PERSON_ID,
                         ITEM_ROW.LONG_ATTENDANCE,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 6
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 12
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 6
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 6, SQL%ROWCOUNT);
      END IF;
    --插入 1 year ～ 的数据  >>> [DIVISION 5] Thâm niên T: 12 <= T < 24 tháng (1 năm)
    ELSIF ITEM_ROW.DIVISION = 5 THEN
      IF ITEM_ROW.BASIC > 0 THEN
        --插入基本工资标准  -> Lương cơ bản (cột BASIC) => PARAM_NO = 1
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,1,PPO.PERSON_ID,
                         ITEM_ROW.BASIC,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 12
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 24
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 1
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 1, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.FULL_ATTEND > 0 THEN
        --插入满勤奖标准  -> Thưởng chuyên cần (cột FULL_ATTEND) => PARAM_NO = 7
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,7,PPO.PERSON_ID,
                         ITEM_ROW.FULL_ATTEND,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 12
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 24
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 7
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 7, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.TRANSPORTATION > 0 THEN
        --插入交通补贴标准  -> Phụ cấp đi lại (cột TRANSPORTATION) => PARAM_NO = 5
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,5,PPO.PERSON_ID,
                         ITEM_ROW.TRANSPORTATION,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 12
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 24
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 5
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 5, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.LONG_ATTENDANCE > 0 THEN
        --插入工龄补贴标准  -> Phụ cấp thâm niên (cột LONG_ATTENDANCE) => PARAM_NO = 6
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,6,PPO.PERSON_ID,
                         ITEM_ROW.LONG_ATTENDANCE,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 12
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 24
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 6
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 6, SQL%ROWCOUNT);
      END IF;
    --插入 2 year ～ 的数据  >>> [DIVISION 6] Thâm niên T: 24 <= T < 36 tháng (2 năm)
    ELSIF ITEM_ROW.DIVISION = 6 THEN
      IF ITEM_ROW.BASIC > 0 THEN
        --插入基本工资标准  -> Lương cơ bản (cột BASIC) => PARAM_NO = 1
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,1,PPO.PERSON_ID,
                         ITEM_ROW.BASIC,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 24
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 36
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 1
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 1, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.FULL_ATTEND > 0 THEN
        --插入满勤奖标准  -> Thưởng chuyên cần (cột FULL_ATTEND) => PARAM_NO = 7
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,7,PPO.PERSON_ID,
                         ITEM_ROW.FULL_ATTEND,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 24
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 36
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 7
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 7, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.TRANSPORTATION > 0 THEN
        --插入交通补贴标准  -> Phụ cấp đi lại (cột TRANSPORTATION) => PARAM_NO = 5
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,5,PPO.PERSON_ID,
                         ITEM_ROW.TRANSPORTATION,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 24
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 36
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 5
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 5, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.LONG_ATTENDANCE > 0 THEN
        --插入工龄补贴标准  -> Phụ cấp thâm niên (cột LONG_ATTENDANCE) => PARAM_NO = 6
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,6,PPO.PERSON_ID,
                         ITEM_ROW.LONG_ATTENDANCE,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 24
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 36
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 6
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 6, SQL%ROWCOUNT);
      END IF;
    --插入 3 year ～ 的数据  >>> [DIVISION 7] Thâm niên T: 36 <= T < 48 tháng (3 năm)
    ELSIF ITEM_ROW.DIVISION = 7 THEN
      IF ITEM_ROW.BASIC > 0 THEN
        --插入基本工资标准  -> Lương cơ bản (cột BASIC) => PARAM_NO = 1
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,1,PPO.PERSON_ID,
                         ITEM_ROW.BASIC,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 36
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 48
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 1
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 1, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.FULL_ATTEND > 0 THEN
        --插入满勤奖标准  -> Thưởng chuyên cần (cột FULL_ATTEND) => PARAM_NO = 7
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,7,PPO.PERSON_ID,
                         ITEM_ROW.FULL_ATTEND,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 36
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 48
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 7
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 7, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.TRANSPORTATION > 0 THEN
        --插入交通补贴标准  -> Phụ cấp đi lại (cột TRANSPORTATION) => PARAM_NO = 5
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,5,PPO.PERSON_ID,
                         ITEM_ROW.TRANSPORTATION,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 36
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 48
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 5
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 5, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.LONG_ATTENDANCE > 0 THEN
        --插入工龄补贴标准  -> Phụ cấp thâm niên (cột LONG_ATTENDANCE) => PARAM_NO = 6
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,6,PPO.PERSON_ID,
                         ITEM_ROW.LONG_ATTENDANCE,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 36
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 48
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 6
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 6, SQL%ROWCOUNT);
      END IF;
    --插入 4 year ～ 的数据  >>> [DIVISION 8] Thâm niên T: 48 <= T < 60 tháng (4 năm)
    ELSIF ITEM_ROW.DIVISION = 8 THEN
      IF ITEM_ROW.BASIC > 0 THEN
        --插入基本工资标准  -> Lương cơ bản (cột BASIC) => PARAM_NO = 1
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,1,PPO.PERSON_ID,
                         ITEM_ROW.BASIC,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 48
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 60
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 1
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 1, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.FULL_ATTEND > 0 THEN
        --插入满勤奖标准  -> Thưởng chuyên cần (cột FULL_ATTEND) => PARAM_NO = 7
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,7,PPO.PERSON_ID,
                         ITEM_ROW.FULL_ATTEND,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 48
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 60
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 7
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 7, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.TRANSPORTATION > 0 THEN
        --插入交通补贴标准  -> Phụ cấp đi lại (cột TRANSPORTATION) => PARAM_NO = 5
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,5,PPO.PERSON_ID,
                         ITEM_ROW.TRANSPORTATION,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 48
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 60
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 5
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 5, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.LONG_ATTENDANCE > 0 THEN
        --插入工龄补贴标准  -> Phụ cấp thâm niên (cột LONG_ATTENDANCE) => PARAM_NO = 6
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,6,PPO.PERSON_ID,
                         ITEM_ROW.LONG_ATTENDANCE,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 48
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 60
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 6
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 6, SQL%ROWCOUNT);
      END IF;
    --插入 5 year ～ 的数据  >>> [DIVISION 9] Thâm niên T: 60 <= T < 72 tháng (5 năm)
    ELSIF ITEM_ROW.DIVISION = 9 THEN

      IF ITEM_ROW.BASIC > 0 THEN
        --插入基本工资标准  -> Lương cơ bản (cột BASIC) => PARAM_NO = 1
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,1,PPO.PERSON_ID,
                         ITEM_ROW.BASIC,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 60
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 72
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 1
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 1, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.FULL_ATTEND > 0 THEN
        --插入满勤奖标准  -> Thưởng chuyên cần (cột FULL_ATTEND) => PARAM_NO = 7
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,7,PPO.PERSON_ID,
                         ITEM_ROW.FULL_ATTEND,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 60
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 72
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 7
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 7, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.TRANSPORTATION > 0 THEN
        --插入交通补贴标准  -> Phụ cấp đi lại (cột TRANSPORTATION) => PARAM_NO = 5
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,5,PPO.PERSON_ID,
                         ITEM_ROW.TRANSPORTATION,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 60
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 72
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 5
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 5, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.LONG_ATTENDANCE > 0 THEN
        --插入工龄补贴标准  -> Phụ cấp thâm niên (cột LONG_ATTENDANCE) => PARAM_NO = 6
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,6,PPO.PERSON_ID,
                         ITEM_ROW.LONG_ATTENDANCE,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 60
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < 72
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 6
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 6, SQL%ROWCOUNT);
      END IF;

      --插入 6 year ～ 的数据  >>> [DIVISION 10] Thâm niên T: T >= 72 tháng (từ 6 năm trở lên, không giới hạn trên)
    ELSIF ITEM_ROW.DIVISION = 10 THEN

      IF ITEM_ROW.BASIC > 0 THEN
        --插入基本工资标准  -> Lương cơ bản (cột BASIC) => PARAM_NO = 1
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,1,PPO.PERSON_ID,
                         ITEM_ROW.BASIC,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 72
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 1
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 1, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.FULL_ATTEND > 0 THEN
        --插入满勤奖标准  -> Thưởng chuyên cần (cột FULL_ATTEND) => PARAM_NO = 7
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,7,PPO.PERSON_ID,
                         ITEM_ROW.FULL_ATTEND,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 72
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 7
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 7, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.TRANSPORTATION > 0 THEN
        --插入交通补贴标准  -> Phụ cấp đi lại (cột TRANSPORTATION) => PARAM_NO = 5
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,5,PPO.PERSON_ID,
                         ITEM_ROW.TRANSPORTATION,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 72
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 5
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 5, SQL%ROWCOUNT);
      END IF;
      IF ITEM_ROW.LONG_ATTENDANCE > 0 THEN
        --插入工龄补贴标准  -> Phụ cấp thâm niên (cột LONG_ATTENDANCE) => PARAM_NO = 6
        INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                          ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
               SELECT PA_PARAM_DATA_SEQ.NEXTVAL,6,PPO.PERSON_ID,
                         ITEM_ROW.LONG_ATTENDANCE,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                         'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                  FROM PA_PAY_OBJECT PPO
                 WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                    AND PPO.PERSON_ID IN(
                        SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                        AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= 72
                    )
                    AND PPO.PERSON_ID NOT IN(
                        SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                        WHERE PPD.CPNY_ID = 'HTSV'
                           AND PPD.PARAM_NO = 6
                           AND PPD.START_DATE <= V_PERIOD_END
                           AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                           -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                           AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                                OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                    AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                    );
        LOG_INS(ITEM_ROW.DIVISION, 6, SQL%ROWCOUNT);
      END IF;
    END IF; -- DIVISION khác 1..10 bị bỏ qua

    -- [2026/12/06] LƯƠNG THỬ VIỆC (PARAM_NO = 2) CHO NHÂN VIÊN CÓ THÂM NIÊN CŨ (EXCEPTIONAL_SENIORITY > 0)
    --   Nhân viên cũ quay lại làm việc: lương thử việc KHÔNG lấy mức thử việc của DIVISION 1 mà được nâng lên
    --   bằng BASIC của DIVISION ứng với thâm niên T = MONTHS_BETWEEN + EXCEPTIONAL_SENIORITY.
    --   Nhân viên không có thâm niên cũ vẫn lấy PARAM_NO = 2 từ DIVISION 1 như trước (đã loại trừ lẫn nhau).
    IF ITEM_ROW.DIVISION BETWEEN 2 AND 10 AND ITEM_ROW.BASIC > 0 THEN
      -- Khoảng thâm niên của DIVISION - PHẢI khớp với điều kiện MONTHS_BETWEEN ở các nhánh ELSIF phía trên
      V_SEN_MIN := CASE ITEM_ROW.DIVISION WHEN 2 THEN 0  WHEN 3 THEN 3  WHEN 4 THEN 6  WHEN 5 THEN 12 WHEN 6 THEN 24
                                          WHEN 7 THEN 36 WHEN 8 THEN 48 WHEN 9 THEN 60 ELSE 72 END;
      V_SEN_MAX := CASE ITEM_ROW.DIVISION WHEN 2 THEN 3  WHEN 3 THEN 6  WHEN 4 THEN 12 WHEN 5 THEN 24 WHEN 6 THEN 36
                                          WHEN 7 THEN 48 WHEN 8 THEN 60 WHEN 9 THEN 72 ELSE NULL END; -- NULL = không giới hạn trên (DIVISION 10)
      INSERT INTO PA_PARAM_DATA(PARAM_DATA_NO,PARAM_NO,PERSON_ID,RETURN_VALUE,START_MONTH,END_MONTH,CPNY_ID
                                        ,CREATE_DATE,CREATED_BY,ACTIVITY,START_DATE,END_DATE)
             SELECT PA_PARAM_DATA_SEQ.NEXTVAL,2,PPO.PERSON_ID,
                       ITEM_ROW.BASIC,ITEM_ROW.START_MONTH,ITEM_ROW.END_MONTH,
                       'HTSV',SYSDATE,'BEFORE_CAL',1,ITEM_ROW.EFF_START_DATE,ITEM_ROW.EFF_END_DATE
                FROM PA_PAY_OBJECT PPO
               WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                  AND PPO.PERSON_ID IN(
                      SELECT HRE.PERSON_ID FROM HR_EMPLOYEE HRE WHERE HRE.CPNY_ID = 'HTSV'AND HRE.POST_GRADE_NO IN ('90000325', '90000382')
                      AND NVL(HRE.EXCEPTIONAL_SENIORITY, 0) > 0
                      AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) > 0
                      AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) >= V_SEN_MIN
                      AND (MONTHS_BETWEEN(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),NVL(HRE.WORKER_DATE_STARTED, HRE.DATE_STARTED)) + NVL(HRE.EXCEPTIONAL_SENIORITY, 0)) < NVL(V_SEN_MAX, 999999)
                  )
                  AND PPO.PERSON_ID NOT IN(
                      SELECT PPD.PERSON_ID FROM PA_PARAM_DATA PPD
                      WHERE PPD.CPNY_ID = 'HTSV'
                         AND PPD.PARAM_NO = 2
                         AND PPD.START_DATE <= V_PERIOD_END
                         AND NVL(PPD.END_DATE, DATE '9999-12-31') >= V_PERIOD_START
                         -- Dòng BEFORE_CAL vừa insert ở lần lặp trước chỉ chặn khi trùng khoảng ngày với dòng hiện tại
                         AND (NVL(PPD.CREATED_BY, '#') <> 'BEFORE_CAL'
                              OR (PPD.START_DATE <= NVL(ITEM_ROW.EFF_END_DATE, DATE '9999-12-31')
                                  AND NVL(PPD.END_DATE, DATE '9999-12-31') >= ITEM_ROW.EFF_START_DATE))
                  );
      LOG_INS(ITEM_ROW.DIVISION, 2, SQL%ROWCOUNT);
    END IF;
  END LOOP;

  -- B5. Chốt dữ liệu tham số, in tổng kết; sau đó caller tính lương dựa trên PA_PARAM_DATA vừa sinh.
  COMMIT;
  IF VAR_LOG_FLAG = 1 THEN
     DBMS_OUTPUT.PUT_LINE(TO_CHAR(SYSDATE, 'HH24:MI:SS') || ' DONE: tong INSERT ' || V_TOTAL_ROWS || ' rows, '
                          || TO_CHAR((DBMS_UTILITY.GET_TIME - V_T_BEGIN) / 100, 'FM999990.00') || 's');
  END IF;
  DBMS_APPLICATION_INFO.SET_MODULE(NULL, NULL);
  DBMS_APPLICATION_INFO.SET_CLIENT_INFO(NULL);
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

