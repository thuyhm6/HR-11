/** Tương ứng EssGoAbroadRegisterDto.java - 1 đợt quyết định tăng lương (dropdown "Quyết định"). */
export interface EssGoAbroadRegisterDto {
  seq: string;
  registerType: string;
  registerTypeName: string;
  registerDate: string;
}

/** Tương ứng EssGoAbroadDto.java - thông báo tăng lương của nhân viên đang đăng nhập theo 1 đợt. */
export interface EssGoAbroadDto {
  seq: string;
  registerSeq: string;
  empId: string;
  personId: string;
  localName: string;
  basicSalary: string;
  positionSalary: string;
  transportSalary: string;
  deptName: string;
  postFamilyName: string;
  postGradeName: string;
  positionName: string;
  empTypeCodeName: string;
  remarks: string;
}
