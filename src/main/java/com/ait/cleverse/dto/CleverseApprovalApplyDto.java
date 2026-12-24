package com.ait.cleverse.dto;

/**
 * Đơn xin phép trao đổi với hộp phê duyệt Cleverse. Port từ kết quả sys.endEmail
 * getWaitSendApplyInfoList / getSynchronizationApprovalList / getApplyLeaveData (Hanwha_HAE).
 */
public class CleverseApprovalApplyDto {

    private String applyNo;
    private String personId;
    private String localName;
    private String englishName;
    private String empId;
    private String deptName;
    private String positionName;
    private String applyTypeNo;
    private String applyTypeCode;
    private String applyTypeName;
    private String applyTypeNameKo;
    private String applyTypeNameVi;
    private String applyTime;
    private String fromTime;
    private String toTime;
    private String applyLength;
    private String attLength;
    private String otLength;
    private String otTotalMonth;
    private String remark;
    private String misDocId;
    /** Trạng thái duyệt của đơn (14014306 Gửi, 14014307 Đang duyệt, 14014308/09/10 đã kết thúc) */
    private String affirmFlag;
    /** 1: đơn nghỉ bắt đầu sau giờ vào ca (cần báo bảo vệ) - chỉ dùng khi đồng bộ trạng thái */
    private String timeFlag;
    /** Nguồn đơn: LEAVE / OT / CARD (nghỉ bất thường) / TRAINING - selectWaitSendApplyList */
    private String applySource;

    /** Tên loại đơn tiếng Anh - dùng cho tiêu đề văn bản Cleverse */
    private String applyTypeNameEn;
    /** Ngày làm việc của đơn (ngày tăng ca / ngày bắt đầu nghỉ) DD/MM/YYYY */
    private String workDate;
    /** Tên trạng thái duyệt tiếng Hàn (cột 결재상태) */
    private String affirmFlagNameKo;
    /** Tổng giờ tăng ca lũy kế năm (cột 금년누적시간) - chỉ đơn tăng ca */
    private String otTotalYear;
    /** 1: người xin tick "Bảo cơm / Nghỉ ngơi (30')" - DEDUCT_YN (cột 식사여부) */
    private String mealYn;

    /** Song ngữ Việt/Hàn trên văn bản Cleverse: tên phòng ban / chức vụ tiếng Hàn, trạng thái duyệt tiếng Việt */
    private String deptNameKo;
    private String positionNameKo;
    private String affirmFlagNameVi;

    /** Thông tin phép năm (giống bảng "Thông tin nghỉ phép năm" trên HR) - chỉ đơn nghỉ phép năm (LEAVE_TYPE_CODE = '26') */
    private String vacTotal;
    private String vacUsed;
    private String vacRemain;

    public String getVacTotal() { return vacTotal; }
    public void setVacTotal(String vacTotal) { this.vacTotal = vacTotal; }
    public String getVacUsed() { return vacUsed; }
    public void setVacUsed(String vacUsed) { this.vacUsed = vacUsed; }
    public String getVacRemain() { return vacRemain; }
    public void setVacRemain(String vacRemain) { this.vacRemain = vacRemain; }

    public String getDeptNameKo() { return deptNameKo; }
    public void setDeptNameKo(String deptNameKo) { this.deptNameKo = deptNameKo; }
    public String getPositionNameKo() { return positionNameKo; }
    public void setPositionNameKo(String positionNameKo) { this.positionNameKo = positionNameKo; }
    public String getAffirmFlagNameVi() { return affirmFlagNameVi; }
    public void setAffirmFlagNameVi(String affirmFlagNameVi) { this.affirmFlagNameVi = affirmFlagNameVi; }

    public String getApplyTypeNameEn() { return applyTypeNameEn; }
    public void setApplyTypeNameEn(String applyTypeNameEn) { this.applyTypeNameEn = applyTypeNameEn; }
    public String getWorkDate() { return workDate; }
    public void setWorkDate(String workDate) { this.workDate = workDate; }
    public String getAffirmFlagNameKo() { return affirmFlagNameKo; }
    public void setAffirmFlagNameKo(String affirmFlagNameKo) { this.affirmFlagNameKo = affirmFlagNameKo; }
    public String getOtTotalYear() { return otTotalYear; }
    public void setOtTotalYear(String otTotalYear) { this.otTotalYear = otTotalYear; }
    public String getMealYn() { return mealYn; }
    public void setMealYn(String mealYn) { this.mealYn = mealYn; }

    public String getTimeFlag() { return timeFlag; }
    public void setTimeFlag(String timeFlag) { this.timeFlag = timeFlag; }
    public String getApplySource() { return applySource; }
    public void setApplySource(String applySource) { this.applySource = applySource; }

    public String getApplyNo() { return applyNo; }
    public void setApplyNo(String applyNo) { this.applyNo = applyNo; }

    public String getPersonId() { return personId; }
    public void setPersonId(String personId) { this.personId = personId; }

    public String getLocalName() { return localName; }
    public void setLocalName(String localName) { this.localName = localName; }

    public String getEnglishName() { return englishName; }
    public void setEnglishName(String englishName) { this.englishName = englishName; }

    public String getEmpId() { return empId; }
    public void setEmpId(String empId) { this.empId = empId; }

    public String getDeptName() { return deptName; }
    public void setDeptName(String deptName) { this.deptName = deptName; }

    public String getPositionName() { return positionName; }
    public void setPositionName(String positionName) { this.positionName = positionName; }

    public String getApplyTypeNo() { return applyTypeNo; }
    public void setApplyTypeNo(String applyTypeNo) { this.applyTypeNo = applyTypeNo; }

    public String getApplyTypeCode() { return applyTypeCode; }
    public void setApplyTypeCode(String applyTypeCode) { this.applyTypeCode = applyTypeCode; }

    public String getApplyTypeName() { return applyTypeName; }
    public void setApplyTypeName(String applyTypeName) { this.applyTypeName = applyTypeName; }

    public String getApplyTypeNameKo() { return applyTypeNameKo; }
    public void setApplyTypeNameKo(String applyTypeNameKo) { this.applyTypeNameKo = applyTypeNameKo; }

    public String getApplyTypeNameVi() { return applyTypeNameVi; }
    public void setApplyTypeNameVi(String applyTypeNameVi) { this.applyTypeNameVi = applyTypeNameVi; }

    public String getApplyTime() { return applyTime; }
    public void setApplyTime(String applyTime) { this.applyTime = applyTime; }

    public String getFromTime() { return fromTime; }
    public void setFromTime(String fromTime) { this.fromTime = fromTime; }

    public String getToTime() { return toTime; }
    public void setToTime(String toTime) { this.toTime = toTime; }

    public String getApplyLength() { return applyLength; }
    public void setApplyLength(String applyLength) { this.applyLength = applyLength; }

    public String getAttLength() { return attLength; }
    public void setAttLength(String attLength) { this.attLength = attLength; }

    public String getOtLength() { return otLength; }
    public void setOtLength(String otLength) { this.otLength = otLength; }

    public String getOtTotalMonth() { return otTotalMonth; }
    public void setOtTotalMonth(String otTotalMonth) { this.otTotalMonth = otTotalMonth; }

    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }

    public String getMisDocId() { return misDocId; }
    public void setMisDocId(String misDocId) { this.misDocId = misDocId; }

    public String getAffirmFlag() { return affirmFlag; }
    public void setAffirmFlag(String affirmFlag) { this.affirmFlag = affirmFlag; }
}
