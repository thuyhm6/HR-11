import { HmclColumnDef, HmclColumnGroup } from './hrm-manage-count-info-list.model';

/** Cột cố định (sau cột STT). */
export const HMCL_FIXED_COLUMNS: HmclColumnDef[] = [
  { field: 'localName', labelKey: 'hmcl.col.localName', fallback: 'Họ và tên', width: '180px' },
  { field: 'empId', labelKey: 'hmcl.col.empId', fallback: 'ID', width: '100px', align: 'center' },
  { field: 'postGradeName', labelKey: 'hmcl.col.postGrade', fallback: 'Chức vụ', width: '130px' },
  { field: 'teamName', labelKey: 'hmcl.col.team', fallback: 'Team', width: '160px' },
  { field: 'partName', labelKey: 'hmcl.col.part', fallback: 'Part', width: '160px' },
  { field: 'cellName', labelKey: 'hmcl.col.cell', fallback: 'Cell', width: '160px' },
  { field: 'dateLeft', labelKey: 'hmcl.col.dateLeft', fallback: 'Ngày nghỉ việc', width: '115px', align: 'center' },
  { field: 'dateStarted', labelKey: 'hmcl.col.dateStarted', fallback: 'Ngày vào công ty', width: '120px', align: 'center' },
  { field: 'contractTypeName', labelKey: 'hmcl.col.contractType', fallback: 'Loại hợp đồng hiện tại', width: '180px' },
];

/**
 * Cột chọn thêm, nhóm theo bảng nguồn. field phải khớp HrmManageCountInfoServiceImpl.EXTRA_COLUMNS và
 * các nhánh <if test="extraColumns.contains(...)"> trong HrmManageCountInfoMapper.xml.
 */
export const HMCL_EXTRA_GROUPS: HmclColumnGroup[] = [
  {
    labelKey: 'hmcl.group.employee', fallback: 'Thông tin nhân viên',
    columns: [
      { field: 'englishName', labelKey: 'hmcl.col.englishName', fallback: 'Tên tiếng Anh', width: '160px' },
      { field: 'deptName', labelKey: 'hmcl.col.deptName', fallback: 'Phòng ban', width: '200px' },
      { field: 'postFamilyName', labelKey: 'hmcl.col.postFamily', fallback: 'Nhóm nhân viên', width: '130px' },
      { field: 'positionName', labelKey: 'hmcl.col.position', fallback: 'Vị trí', width: '140px' },
      { field: 'empTypeName', labelKey: 'hmcl.col.empType', fallback: 'Loại nhân viên', width: '130px' },
      { field: 'empOfficeName', labelKey: 'hmcl.col.empOffice', fallback: 'Trạng thái làm việc', width: '130px' },
      { field: 'mainBusinessName', labelKey: 'hmcl.col.mainBusiness', fallback: 'Nghiệp vụ chính', width: '170px' },
      { field: 'costCenterName', labelKey: 'hmcl.col.costCenter', fallback: 'Cost center', width: '150px' },
      { field: 'shiftName', labelKey: 'hmcl.col.shift', fallback: 'Ca làm việc', width: '130px' },
      { field: 'dateGroupEntry', labelKey: 'hmcl.col.dateGroupEntry', fallback: 'Ngày vào tập đoàn', width: '120px', align: 'center' },
      { field: 'endProbationDate', labelKey: 'hmcl.col.endProbationDate', fallback: 'Ngày hết thử việc', width: '120px', align: 'center' },
      { field: 'seniority', labelKey: 'hmcl.col.seniority', fallback: 'Thâm niên (năm)', width: '110px', align: 'right' },
    ],
  },
  {
    labelKey: 'hmcl.group.personal', fallback: 'Thông tin cá nhân',
    columns: [
      { field: 'sexName', labelKey: 'hmcl.col.sex', fallback: 'Giới tính', width: '90px', align: 'center' },
      { field: 'dob', labelKey: 'hmcl.col.dob', fallback: 'Ngày sinh', width: '110px', align: 'center' },
      { field: 'age', labelKey: 'hmcl.col.age', fallback: 'Tuổi', width: '70px', align: 'right' },
      { field: 'idcardNo', labelKey: 'hmcl.col.idcardNo', fallback: 'Số CCCD/CMND', width: '140px' },
      { field: 'idcardStartDate', labelKey: 'hmcl.col.idcardStartDate', fallback: 'Ngày cấp CCCD', width: '120px', align: 'center' },
      { field: 'issuingAuthority', labelKey: 'hmcl.col.issuingAuthority', fallback: 'Nơi cấp CCCD', width: '180px' },
      { field: 'nationalityName', labelKey: 'hmcl.col.nationality', fallback: 'Quốc tịch', width: '110px' },
      { field: 'nationName', labelKey: 'hmcl.col.nation', fallback: 'Dân tộc', width: '100px' },
      { field: 'religion', labelKey: 'hmcl.col.religion', fallback: 'Tôn giáo', width: '100px' },
      { field: 'origin', labelKey: 'hmcl.col.origin', fallback: 'Nguyên quán', width: '180px' },
      { field: 'regPlace', labelKey: 'hmcl.col.regPlace', fallback: 'Nơi sinh', width: '180px' },
      { field: 'maritalStatusName', labelKey: 'hmcl.col.maritalStatus', fallback: 'Tình trạng hôn nhân', width: '130px' },
      { field: 'cellphone', labelKey: 'hmcl.col.cellphone', fallback: 'Điện thoại di động', width: '130px' },
      { field: 'homePhone', labelKey: 'hmcl.col.homePhone', fallback: 'Điện thoại nhà', width: '120px' },
      { field: 'email', labelKey: 'hmcl.col.email', fallback: 'Email công ty', width: '200px' },
      { field: 'emailSecond', labelKey: 'hmcl.col.emailSecond', fallback: 'Email cá nhân', width: '200px' },
    ],
  },
  {
    labelKey: 'hmcl.group.education', fallback: 'Học vấn (bằng cấp mới nhất)',
    columns: [
      { field: 'degreeName', labelKey: 'hmcl.col.degree', fallback: 'Trình độ học vấn', width: '140px' },
      { field: 'institutionName', labelKey: 'hmcl.col.institution', fallback: 'Trường', width: '200px' },
      { field: 'subject', labelKey: 'hmcl.col.subject', fallback: 'Chuyên ngành', width: '170px' },
      { field: 'graduationDate', labelKey: 'hmcl.col.graduationDate', fallback: 'Ngày tốt nghiệp', width: '120px', align: 'center' },
    ],
  },
  {
    labelKey: 'hmcl.group.address', fallback: 'Địa chỉ',
    columns: [
      { field: 'currentAddress', labelKey: 'hmcl.col.currentAddress', fallback: 'Địa chỉ hiện tại', width: '260px' },
      { field: 'permanentAddress', labelKey: 'hmcl.col.permanentAddress', fallback: 'Địa chỉ thường trú', width: '260px' },
    ],
  },
  {
    labelKey: 'hmcl.group.emergency', fallback: 'Liên hệ khẩn cấp',
    columns: [
      { field: 'emerName', labelKey: 'hmcl.col.emerName', fallback: 'Người liên hệ khẩn cấp', width: '170px' },
      { field: 'emerRelation', labelKey: 'hmcl.col.emerRelation', fallback: 'Quan hệ', width: '110px' },
      { field: 'emerPhone', labelKey: 'hmcl.col.emerPhone', fallback: 'SĐT liên hệ khẩn cấp', width: '140px' },
      { field: 'emerAddress', labelKey: 'hmcl.col.emerAddress', fallback: 'Địa chỉ liên hệ khẩn cấp', width: '240px' },
    ],
  },
  {
    labelKey: 'hmcl.group.family', fallback: 'Gia đình',
    columns: [
      { field: 'familyCount', labelKey: 'hmcl.col.familyCount', fallback: 'Số thành viên gia đình', width: '120px', align: 'right' },
      { field: 'familyMembers', labelKey: 'hmcl.col.familyMembers', fallback: 'Thành viên gia đình', width: '320px' },
    ],
  },
  {
    labelKey: 'hmcl.group.contract', fallback: 'Hợp đồng hiện tại',
    columns: [
      { field: 'contractStartDate', labelKey: 'hmcl.col.contractStartDate', fallback: 'Ngày bắt đầu hợp đồng', width: '130px', align: 'center' },
      { field: 'contractEndDate', labelKey: 'hmcl.col.contractEndDate', fallback: 'Ngày kết thúc hợp đồng', width: '130px', align: 'center' },
    ],
  },
];

export const HMCL_EXTRA_COLUMNS: HmclColumnDef[] = HMCL_EXTRA_GROUPS.flatMap((g) => g.columns);
