CREATE OR REPLACE PACKAGE PKG_PA_WORK_FLOW_DATE AUTHID CURRENT_USER IS
  /******************************************************************************
     NAME:       PKG_PA_WORK_FLOW_DATE
     PURPOSE:    Quy trình tính lương cho dự án mới HVV-VHR - tính lương THEO NGÀY.
                 - 'paMonthCal' (Tính lương): gọi PA_MONTH_CAL_DATE_P (START_DATE/END_DATE + PRORATE_TYPE).
                 - Các bước khác (createPaObj, arLockYes/No, arMonthCal, paConfirm, paOpen, paUnConfirm,
                   paUnOpen): chuyển nguyên sang PKG_PA_WORK_FLOW.PA_WORKFLOW_EXECUTE.
                 PKG_PA_WORK_FLOW / PA_MONTH_CAL_P giữ nguyên cho dự án cũ Hanwha_HTSV (dùng chung database).

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2026/10/14                   1. Created
  ******************************************************************************/

  procedure PA_WORKFLOW_EXECUTE(IN_PAY_SCHEDULE_NO IN NUMBER,
                                IN_ADMIN_ID        IN VARCHAR2,
                                IN_ADMIN_IP        IN VARCHAR2,
                                IN_CPNY_ID         IN VARCHAR2,
                                IN_EXEC_TYPE       IN VARCHAR2,
                                V_RETURN           IN OUT VARCHAR2);

end PKG_PA_WORK_FLOW_DATE;
/

