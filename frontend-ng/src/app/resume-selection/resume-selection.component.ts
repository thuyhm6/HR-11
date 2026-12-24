import { CommonModule, formatDate } from '@angular/common';
import { Component, OnInit, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzMessageService } from 'ng-zorro-antd/message';
import * as XLSX from 'xlsx';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { CodeItem } from '../hrm-info-search/hrm-info-search.model';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { CPNY_HAE, REC_COMMON_I18N_KEYS, REC_TYPE } from '../shared/recruit/recruit-common.model';
import { RecruitCommonService } from '../shared/recruit/recruit-common.service';
import { RecCandidateDetailComponent } from '../shared/recruit/rec-candidate-detail/rec-candidate-detail.component';
import { RecEmployee, RecSearchCriteria } from './resume-selection.model';
import { ResumeSelectionService } from './resume-selection.service';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
const I18N_KEYS = [
  ...REC_COMMON_I18N_KEYS,
  'hr.viewContractByInsert.title.EMPIDANDLOCALNAME', 'hr.hrm.empinfo.mianshiyufou', 'hr.hrm.empinfo.jianlitype',
  'sys.affirm.title.euqal', 'sys.affirm.title.moreThanEqualTo', 'hrm.recruitManage.PINGJUNFENSHU.Z',
  'hrm.recruitManage.BIYECHENGJI.Z', 'hr.viewPersonalInfo.title.SUBJECTNAME', 'main.home.message.chushengriqi',
  'hrm.empinfo.MARITAL_STATUS_NAME', 'ess.personalinfo.title.email', 'hrm.recruit.msg.selectCandidate',
];

/**
 * Bản Angular của /hrm/recruit/resumeSelection (resumeSelection.jsp, Hanwha_HTSV) - Chọn lọc hồ sơ:
 * lọc hồ sơ ứng viên rồi đánh dấu "Sắp xếp phỏng vấn" (REC_TYPE = 1) hoặc "Lưu trữ / dự phòng" (REC_TYPE = 2).
 * Bấm họ tên để xem thông tin ứng viên. Cột/ô lọc khác nhau theo công ty (HTSV / HAE) như JSP gốc.
 * Tiền tố id/class: "rsl".
 */
@Component({
  selector: 'app-resume-selection',
  standalone: true,
  imports: [TableQuickFilterDirective, 
    CommonModule, FormsModule, NzTableModule, NzCardModule, NzInputModule, NzSelectModule, NzButtonModule,
    NzModalModule, TranslatePipe, RecCandidateDetailComponent,
  ],
  templateUrl: './resume-selection.component.html',
  styleUrl: './resume-selection.component.css',
})
export class ResumeSelectionComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  readonly REC_TYPE = REC_TYPE;
  readonly cpnyId = signal('');

  // ── Tìm kiếm ──
  searchKeyword = '';
  searchPostType: string | null = null;
  searchFinalEdu: string | null = null;
  searchCertNumber = '';
  searchTelphone = '';
  searchEqOrMore = '0';
  searchWorkExperience = '';
  searchInterviewedYn: string | null = null;
  searchRecType: string = REC_TYPE.NEW;
  searchAvgFrom = '';
  searchAvgTo = '';
  searchLanguage: string | null = null;
  searchGradAch: string | null = null;

  readonly postTypeOptions = signal<CodeItem[]>([]);
  readonly finalEduOptions = signal<CodeItem[]>([]);
  readonly interviewedOptions = signal<CodeItem[]>([]);
  readonly languageOptions = signal<CodeItem[]>([]);
  readonly gradAchOptions = signal<CodeItem[]>([]);

  readonly rows = signal<RecEmployee[]>([]);
  readonly loading = signal(false);
  readonly saving = signal(false);
  readonly checked = signal<Set<string>>(new Set());
  pageIndex = 1;
  pageSize = 50;

  // ── Popup thông tin ứng viên ──
  detailVisible = false;
  detailNo: string | null = null;

  constructor(
    private readonly api: ResumeSelectionService,
    private readonly common: RecruitCommonService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
    private readonly modal: NzModalService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.common.getCpnyId().subscribe((c) => this.cpnyId.set(c));
    this.common.getCodes('postType').subscribe((l) => this.postTypeOptions.set(l));
    this.common.getCodes('finalEdu').subscribe((l) => this.finalEduOptions.set(l));
    this.common.getCodes('interviewedYn').subscribe((l) => this.interviewedOptions.set(l));
    this.common.getCodes('languageAbility').subscribe((l) => this.languageOptions.set(l));
    this.common.getCodes('graduationAchievement').subscribe((l) => this.gradAchOptions.set(l));
  }

  get isHae(): boolean {
    return this.cpnyId() === CPNY_HAE;
  }

  private t(key: string, fallback: string): string {
    return this.i18n.t(key, fallback);
  }

  // ==================== Danh sách ====================

  search(): void {
    const hae = this.isHae;
    const criteria: RecSearchCriteria = {
      keyword: this.searchKeyword.trim(),
      postTypeCode: hae ? null : this.searchPostType,
      finalEduCode: this.searchFinalEdu,
      certNumber: hae ? this.searchCertNumber.trim() : '',
      empTelphone: hae ? this.searchTelphone.trim() : '',
      eqOrMore: this.searchEqOrMore,
      workExperience: this.searchWorkExperience.trim(),
      interviewedYn: this.searchInterviewedYn,
      recType: this.searchRecType,
      avgScoreFrom: hae ? this.searchAvgFrom.trim() : '',
      avgScoreTo: hae ? this.searchAvgTo.trim() : '',
      languageAbility: hae ? this.searchLanguage : null,
      graduationAchievement: hae ? this.searchGradAch : null,
    };
    this.loading.set(true);
    this.api.getList(criteria).subscribe({
      next: (res) => {
        this.loading.set(false);
        if (!res.success) {
          this.message.error(this.t('common.loadFail', 'Tải dữ liệu thất bại!'));
          return;
        }
        this.rows.set(res.data ?? []);
        this.checked.set(new Set());
        this.pageIndex = 1;
      },
      error: () => {
        this.loading.set(false);
        this.message.error(this.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  // ==================== Checkbox ====================

  isChecked(row: RecEmployee): boolean {
    return !!row.recEmployeeNo && this.checked().has(row.recEmployeeNo);
  }

  toggle(row: RecEmployee, value: boolean): void {
    if (!row.recEmployeeNo) return;
    const next = new Set(this.checked());
    value ? next.add(row.recEmployeeNo) : next.delete(row.recEmployeeNo);
    this.checked.set(next);
  }

  get allChecked(): boolean {
    const rows = this.rows();
    return rows.length > 0 && rows.every((r) => this.isChecked(r));
  }

  get someChecked(): boolean {
    return this.checked().size > 0 && !this.allChecked;
  }

  toggleAll(value: boolean): void {
    this.checked.set(value ? new Set(this.rows().map((r) => r.recEmployeeNo!).filter(Boolean)) : new Set());
  }

  // ==================== Sắp xếp phỏng vấn / Lưu trữ ====================

  updateType(recType: string): void {
    const nos = Array.from(this.checked());
    if (!nos.length) {
      this.message.warning(this.t('hrm.recruit.msg.selectCandidate', 'Vui lòng chọn ứng viên!'));
      return;
    }
    this.modal.confirm({
      nzTitle: this.t('common.confirm', 'Xác nhận'),
      nzContent: this.t('zxc.hr.viewEvaluate.title.SAVE_CONFIRM', 'Đồng ý lưu không?'),
      nzOkText: this.t('common.confirm', 'Xác nhận'),
      nzCancelText: this.t('common.cancel', 'Hủy'),
      nzOnOk: () => this.doUpdateType(nos, recType),
    });
  }

  private doUpdateType(nos: string[], recType: string): void {
    this.saving.set(true);
    this.api.updateType({ recEmployeeNos: nos, recType }).subscribe({
      next: (res) => {
        this.saving.set(false);
        if (!res.success) {
          this.message.error(this.common.errorText(res));
          return;
        }
        this.message.success(this.t('alert.message.add_success', 'Thêm thành công!'));
        this.search();
      },
      error: () => {
        this.saving.set(false);
        this.message.error(this.t('alert.message.add_fail', 'Lưu thất bại!'));
      },
    });
  }

  openDetail(row: RecEmployee): void {
    this.detailNo = row.recEmployeeNo ?? null;
    this.detailVisible = true;
  }

  // ==================== Xuất Excel (.xlsx) ====================

  exportExcel(): void {
    const hae = this.isHae;
    const cols: { label: string; value: (r: RecEmployee) => string | null | undefined; wch: number }[] = [
      { label: this.t('alert.pa.pasalarycanshu.xingming', 'Họ tên'), value: (r) => r.empName, wch: 22 },
      ...(hae ? [
        { label: this.t('hrm.viewpassportFamily.SHENFENZHENGHAOMA.b', 'CMND'), value: (r: RecEmployee) => r.certNumber, wch: 16 },
        { label: this.t('hr.viewPersonalInfo.title.FINAL_SCHOOL', 'Trường tốt nghiệp'), value: (r: RecEmployee) => r.finalSchool, wch: 22 },
      ] : []),
      { label: this.t('hr.viewPersonalInfo.title.FINAL_DEGREE_NAME', 'Trình độ học vấn'), value: (r) => r.finalEduName, wch: 16 },
      { label: this.t('hr.viewPersonalInfo.title.SUBJECTNAME', 'Chuyên ngành'), value: (r) => r.subject, wch: 18 },
      { label: this.t('hrm.addRecPage.workExperience.k', 'Kinh nghiệm'), value: (r) => r.workExperience, wch: 10 },
      ...(hae ? [] : [{ label: this.t('hrm.addRecPage.postDivision.k', 'Vị trí công việc'), value: (r: RecEmployee) => r.postTypeName, wch: 18 }]),
      { label: this.t('empsubject.sexName', 'Giới tính'), value: (r) => r.sexName, wch: 10 },
      { label: this.t('main.home.message.chushengriqi', 'Ngày sinh'), value: (r) => r.empBirthday, wch: 12 },
      { label: this.t('hrm.empinfo.AGE', 'Độ tuổi'), value: (r) => r.age, wch: 8 },
      { label: this.t('hrm.empinfo.MARITAL_STATUS_NAME', 'Tình trạng hôn nhân'), value: (r) => r.maritalStatusName, wch: 14 },
      { label: this.t('hr.viewCondSql.title.GUOJI', 'Quốc tịch'), value: (r) => r.nationalityName, wch: 12 },
      { label: this.t('hrm.viewpassportFamily.SHENFENZHENGHAOMA.b', 'CMND'), value: (r) => r.certNumber, wch: 16 },
      { label: this.t('empsubject.officePhone', 'Điện thoại'), value: (r) => r.empTelphone, wch: 14 },
      { label: this.t('hr.viewRelation.title.FAM_ADDRESS', 'Địa chỉ'), value: (r) => r.empAddress, wch: 30 },
      { label: this.t('ess.personalinfo.title.email', 'Email'), value: (r) => r.empEmail, wch: 22 },
    ];
    const header = [this.t('common.stt', 'STT'), ...cols.map((c) => c.label)];
    const body = this.rows().map((r, i) => [i + 1, ...cols.map((c) => c.value(r) ?? '')]);
    const sheet = XLSX.utils.aoa_to_sheet([header, ...body]);
    sheet['!cols'] = [{ wch: 6 }, ...cols.map((c) => ({ wch: c.wch }))];
    const book = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(book, sheet, 'ResumeSelection');
    XLSX.writeFile(book, `chon_loc_ho_so_${formatDate(new Date(), 'yyyyMMdd', 'en-US')}.xlsx`);
  }
}
